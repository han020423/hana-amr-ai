"""뒤쪽 정지 정해진 문장(12/29, src/blocking.rear_stop_detail·RearStopText, 설정 ipc.rear_stop_fixed_text)의 ROS·모델 없는 단위 검사.

정지 신호 → blocked → 4B 답 → blocked_detail 흐름(StopBlockEvents)에 정지 사실(block_context)을 붙여, 뒤쪽 정지만 설명 세 칸·한국어·expected가
정해진 문장으로 바뀌고 status·이상 알림은 그대로인지, 번역 노드가 덮어쓰지 않는지, ACS flat 형식에 그대로 가는지 본다.
"""
from pathlib import Path
import sys
import unittest

ROOT = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(ROOT))
sys.path.insert(0, str(ROOT / 'scripts'))
from src import blocking as B  # noqa: E402
import event_forwarder as F  # noqa: E402
import event_translator as T  # noqa: E402

S = 1_000_000_000
T0 = 1_000_000 * S
ANSWER = dict(see='Robot stopped; box on yellow crates behind.', implication='No movement shown.', situation='Check behind robot.',
              expected='stays', status='normal')
REAR_EN = ('Something came within 1.0 m behind the robot and it stopped.', 'Please check behind the robot.',
           'The camera faces forward, so the cause is not in the picture.')
REAR_KO = ('로봇 뒤 1.0m에 무언가 가까이 와서 멈췄습니다.', '로봇 뒤를 확인해 주세요.', '카메라가 앞만 비춰 원인은 사진에 보이지 않습니다.')
KEYS = ('see', 'implication', 'situation')


class Fake:
    name = 'fake'

    def __init__(self):
        self.calls = []

    def __call__(self, texts):
        self.calls.append(list(texts))
        return ['번역 ' + t for t in texts]


def rear(front_m=1.09, rear_m=.99, stop='emergency', drive=None):
    return B.block_context(1, stop, T0, front_m, rear_m, None, drive=drive)


class Flow:
    """IPC emit_block 흐름 흉내: 정지 신호 → blocked(정지 사실 기억) → 4B 답 → blocked_detail. 이벤트마다 RearStopText.apply."""

    def __init__(self, enabled=True):
        self.blocks = B.StopBlockEvents()
        self.text = B.RearStopText(enabled)
        self.t = 0.
        self.events = []
        for kind in B.StopBlockEvents.KINDS:
            self.blocks.on_stop(kind, False, self.t, T0)

    def emit(self, events):
        for ev in events:
            self.text.apply(ev)
            self.events.append(ev)
        return events

    def stop(self, context_args, kind='emergency'):
        self.t += .1
        out = self.blocks.on_stop(kind, True, self.t, T0 + int(self.t * S))
        if self.blocks.cur is not None:
            self.text.note(self.blocks.event_id(self.blocks.cur['block_id']), B.block_context(self.blocks.cur['block_id'], kind, T0, *context_args))
        return self.emit(out)

    def release(self):
        out = []
        for _ in range(12):
            self.t += .1
            for k in B.StopBlockEvents.KINDS:
                out += self.blocks.on_stop(k, False, self.t, T0 + int(self.t * S))
        return self.emit(out)

    def answer(self, block_id, answer=ANSWER):
        stamp = self.blocks.segments[block_id - 1]['start']
        item = dict(block_id=block_id, block_stamp_ns=stamp, stamps_ns=[stamp], status=answer['status'], answer=answer, source_id='s')
        return self.emit(self.blocks.on_situation(item))


class RearDetailTests(unittest.TestCase):
    def test_rear_with_distance(self):
        d = B.rear_stop_detail(dict(ANSWER), rear())
        self.assertEqual(tuple(d[k] for k in KEYS), REAR_EN)
        self.assertEqual(tuple(d[k + '_ko'] for k in KEYS), REAR_KO)
        self.assertEqual(d['expected'], 'unknown')
        self.assertEqual(d['status'], 'normal')
        self.assertEqual(B.rear_stop_detail({}, rear(rear_m=.7, stop='deceleration'))['see_ko'], '로봇 뒤 0.7m에 무언가 가까이 와서 멈췄습니다.')
        self.assertEqual(B.rear_stop_detail({}, rear(4.0, 1.23, 'deceleration'))['see'],
                         'Something came within 1.2 m behind the robot and it stopped.')

    def test_rear_without_distance(self):
        for d in (None, float('nan'), 0):
            with self.subTest(d=d):
                out = B.rear_stop_detail(dict(ANSWER), dict(direction='rear', distance_m=d))
                self.assertEqual(out['see'], 'Something came close behind the robot and it stopped.')
                self.assertEqual(out['see_ko'], '로봇 뒤에 무언가 가까이 와서 멈췄습니다.')
                self.assertEqual((out['implication_ko'], out['situation_ko']), REAR_KO[1:])
                self.assertEqual(out['expected'], 'unknown')

    def test_front_and_unknown_keep_answer(self):
        front = B.block_context(1, 'deceleration', T0, 1.49, 2.17)
        unknown = B.block_context(1, 'emergency', T0, 1.6, 2.0)
        self.assertEqual((front['direction'], unknown['direction']), ('front', None))
        for context in (front, unknown, None, {}):
            with self.subTest(context=context):
                detail = dict(ANSWER)
                self.assertIs(B.rear_stop_detail(detail, context), detail)
                self.assertEqual(detail, ANSWER)
        # 누른 키 쪽(12/28): 전진 키면 뒤가 더 가까워도 앞 → 4B 답 그대로
        self.assertIs(B.rear_stop_detail(ANSWER, rear(1.49, 1.03, 'deceleration', drive='forward')), ANSWER)
        self.assertNotEqual(B.rear_stop_detail(ANSWER, rear(1.49, 1.03, 'deceleration', drive='reverse')), ANSWER)

    def test_lidar_distance_is_used(self):
        # 거리는 stop_direction이 고른 뒤 라이다 값(소수 한 자리). 카메라 값(camera_m)은 앞쪽에만 쓰인다
        c = B.block_context(1, 'emergency', T0, 2.41, .98, camera_m=.5)
        self.assertEqual((c['direction'], c['distance_m']), ('front', .5))
        c = B.block_context(1, 'emergency', T0, 2.41, .98)
        self.assertEqual((c['direction'], c['distance_m'], c['lidar_rear_m']), ('rear', 1.0, .98))
        self.assertEqual(B.rear_stop_detail({}, c)['see_ko'], REAR_KO[0])


class FlowTests(unittest.TestCase):
    def test_rear_blocked_detail(self):
        f = Flow()
        blocked = f.stop((1.09, .99))
        self.assertEqual([e['kind'] for e in blocked], ['blocked'])
        self.assertIsNone(blocked[0]['detail'])  # blocked는 지금처럼 설명 없이 바로
        detail = f.answer(1)
        self.assertEqual([e['kind'] for e in detail], ['blocked_detail'])
        d = detail[0]['detail']
        self.assertEqual(tuple(d[k] for k in KEYS), REAR_EN)
        self.assertEqual(tuple(d[k + '_ko'] for k in KEYS), REAR_KO)
        self.assertEqual((d['expected'], d['status']), ('unknown', 'normal'))
        self.assertEqual(detail[0]['event_id'], blocked[0]['event_id'])

    def test_front_blocked_detail_keeps_answer(self):
        f = Flow()
        f.stop((1.49, 2.17), 'deceleration')
        d = f.answer(1)[0]['detail']
        self.assertEqual(d, ANSWER)
        self.assertNotIn('see_ko', d)

    def test_unknown_direction_keeps_answer(self):
        f = Flow()
        f.stop((None, None))
        self.assertEqual(f.answer(1)[0]['detail'], ANSWER)

    def test_status_kept(self):
        # 앞 사진에 쓰러진 사람: 4B status abnormal은 그대로(이상 알림은 IPC EventGate가 4B 답으로 따로 냄, 막힘 설명과 무관)
        f = Flow()
        f.stop((1.09, .99))
        fallen = dict(see='A person lies on the floor ahead.', implication='The person may be hurt.', situation='Send staff now.',
                      expected='stays', status='abnormal')
        d = f.answer(1, fallen)[0]['detail']
        self.assertEqual(d['status'], 'abnormal')
        self.assertEqual(d['see_ko'], REAR_KO[0])
        abnormal = dict(kind='abnormal', see=fallen['see'], implication=fallen['implication'], situation=fallen['situation'],
                        expected='stays', block_event_id=f.blocks.active_block())
        before = dict(abnormal)
        self.assertFalse(f.text.apply(abnormal))  # 이상 이벤트(detail 없음)는 건드리지 않음
        self.assertEqual(abnormal, before)
        from src.situation import EventGate
        self.assertTrue(EventGate().update('abnormal', 0., fallen))

    def test_detail_after_cleared_and_next_block(self):
        # 설명이 cleared 뒤·다음 막힘 시작 뒤에 와도 그 막힘의 정지 사실로
        f = Flow()
        f.stop((1.09, .99))
        self.assertEqual([e['kind'] for e in f.release()], ['cleared'])
        f.stop((.9, 3.0), 'emergency')
        late = f.answer(1)
        self.assertEqual([(e['kind'], e['event_id']) for e in late], [('blocked_detail', f.blocks.event_id(1))])
        self.assertEqual(late[0]['detail']['see_ko'], REAR_KO[0])
        self.assertEqual(f.answer(2)[0]['detail'], ANSWER)  # 둘째는 앞쪽 정지

    def test_disabled_is_old(self):
        for enabled in (True, False):
            f = Flow(enabled)
            f.stop((1.09, .99))
            d = f.answer(1)[0]['detail']
            self.assertEqual(d == ANSWER, not enabled)
        t = B.RearStopText(False)
        t.note('x', rear())
        ev = dict(kind='blocked_detail', event_id='x', detail=dict(ANSWER))
        self.assertFalse(t.apply(ev))
        self.assertEqual(ev['detail'], ANSWER)

    def test_other_kinds_untouched(self):
        t = B.RearStopText()
        t.note('x', rear())
        for ev in (dict(kind='blocked', event_id='x', detail=None), dict(kind='still_blocked', event_id='x'), dict(kind='cleared', event_id='x')):
            before = dict(ev)
            self.assertFalse(t.apply(ev))
            self.assertEqual(ev, before)

    def test_keeps_recent_contexts(self):
        t = B.RearStopText(keep=3)
        for i in range(5):
            t.note(i, rear())
        self.assertEqual(list(t.contexts), [2, 3, 4])


class TranslateAcsTests(unittest.TestCase):
    def rear_event(self):
        f = Flow()
        f.stop((1.09, .99))
        return f.answer(1)[0]

    def test_translator_does_not_overwrite(self):
        ev = self.rear_event()
        fake = Fake()
        new, rows = T.translate_event(ev, fake)
        self.assertEqual(fake.calls, [])
        self.assertEqual(rows, [])
        self.assertEqual(tuple(new['detail'][k + '_ko'] for k in KEYS), REAR_KO)

    def test_translator_front_unchanged(self):
        f = Flow()
        f.stop((1.49, 2.17), 'deceleration')
        fake = Fake()
        new, rows = T.translate_event(f.answer(1)[0], fake)
        self.assertEqual(fake.calls, [[ANSWER[k] for k in KEYS]])
        self.assertEqual(new['detail']['see_ko'], '번역 ' + ANSWER['see'])

    def test_translator_failure_keeps_fixed_korean(self):
        new, _ = T.translate_event(self.rear_event(), None)
        self.assertEqual(new['detail']['situation_ko'], REAR_KO[2])

    def test_acs_flat(self):
        for ev in (self.rear_event(), T.translate_event(self.rear_event(), Fake())[0]):  # 번역 노드 꺼짐 / 켜짐
            out = F.to_acs_flat(dict(ev, time='2026-12-29T10:00:00.000+09:00'))
            self.assertEqual(tuple(out[k + '_ko'] for k in KEYS), REAR_KO)
            self.assertEqual(out['expected'], 'unknown')
            self.assertEqual(out['kind'], 'blocked_detail')
        v2 = F.to_acs(dict(self.rear_event(), time='2026-12-29T10:00:00.000+09:00'))
        self.assertEqual(v2['description']['status'], 'normal')
        self.assertEqual(v2['description']['see'], REAR_EN[0])


class WiringTests(unittest.TestCase):
    def test_ipc_uses_setting(self):
        import json
        self.assertIs(json.loads((ROOT / 'config/ipc_vlm.json').read_text(encoding='utf-8'))['ipc']['rear_stop_fixed_text'], True)
        src = (ROOT / 'scripts/ipc_vlm.py').read_text(encoding='utf-8')
        self.assertIn("RearStopText(self.config['ipc'].get('rear_stop_fixed_text', True))", src)
        self.assertIn('rear_text.note(blocks.event_id(blocks.cur', src)
        emit = src[src.index('def emit_block(ev):'):]
        self.assertLess(emit.index('rear_text.apply(ev)'), emit.index('event_pub.publish'))


if __name__ == '__main__':
    unittest.main()
