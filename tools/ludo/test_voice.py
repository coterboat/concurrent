#!/usr/bin/env python3
"""Tests for the voice measures and the pre-screen (v2.8.2): synthetic takes, no audio files, no network.

    python3 tools/ludo/test_voice.py        (test_ludo.py runs these too, so check.sh does)

The rising-ending cases come from the 9 Dec audio eval: four takes re-intoned to rise over their quiet last
400 ms measured as falling as their originals (end_slope_st -4.57 -> -4.48), because the voicing gate
dropped the quiet last syllable. end_tail_st keeps it. The real clips (not in the repo) measured
end_tail_st -0.66, 0.03, 0.50, 0.53 for the four rising takes, against -1.07 at most for the clean six.
"""
import json
import os
import shutil
import sys
import tempfile
import unittest

sys.dont_write_bytecode = True
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import voice_measure as vm  # noqa: E402
import prescreen as ps  # noqa: E402


def _line(tail_hz, tail_amp=0.12, head=None):
    """1.5 s of voice falling 150 -> 120 Hz, then a quiet 0.4 s last syllable moving tail_hz from 120."""
    x = head if head is not None else [0] * 1600
    x = x + vm._voice(lambda t: 150 - 20 * t, 1.5)
    x += [tail_amp * v for v in vm._voice(lambda t: 120 + tail_hz * t / 0.4, 0.4)]
    return x + [0] * 3200


class Fixture(unittest.TestCase):
    def setUp(self):
        self.d = tempfile.mkdtemp()

    def tearDown(self):
        shutil.rmtree(self.d, ignore_errors=True)

    def wav(self, name, x):
        p = os.path.join(self.d, name)
        vm._write_wav(p, x)
        return p


class RisingEnding(Fixture):
    def test_a_quiet_rising_last_syllable_is_measured(self):
        rise = vm.measure(self.wav("rise.wav", _line(+45)), detail=True)
        fall = vm.measure(self.wav("fall.wav", _line(-25)), detail=True)
        ## the old measure can't tell them apart (the eval's miss), and is left as it was
        self.assertAlmostEqual(rise["end_slope_st"], fall["end_slope_st"], delta=0.3)
        self.assertLess(rise["end_slope_st"], -0.5)
        ## the tail measure can
        self.assertGreater(rise["end_tail_st"], ps.RULES["end_tail_st"])
        self.assertLess(fall["end_tail_st"], ps.RULES["end_tail_st"] - 1.5)

    def test_the_prescreen_flags_it_and_not_its_falling_twin(self):
        text = "Fall back in good order."
        self.assertIn("no fall", ps.screen(self.wav("rise.wav", _line(+45)), text)["short"])
        self.assertNotIn("no fall", ps.screen(self.wav("fall.wav", _line(-25)), text)["short"])

    def test_a_shout_or_a_question_may_end_high(self):
        p = self.wav("rise.wav", _line(+45))
        self.assertNotIn("no fall", ps.screen(p, "Keep at them!")["short"])
        self.assertNotIn("no fall", ps.screen(p, "Who goes there?")["short"])

    def test_the_default_measure_is_unchanged(self):
        m = vm.measure(self.wav("fall.wav", _line(-25)))
        self.assertEqual(set(m), {"dur", "gap", "f0", "end_slope_st"})


class Levels(Fixture):
    def test_a_clean_line_passes(self):
        r = ps.screen(self.wav("ok.wav", _line(-25)), "Fall back in good order.")
        self.assertEqual(r["flags"], [], r)
        self.assertEqual(r["chip"], "")

    def test_clipping(self):
        x = [max(-32767, min(32767, 4 * v)) for v in _line(-25)]
        self.assertIn("clips", ps.screen(self.wav("hot.wav", x), "Fall back.")["short"])

    def test_cut_at_either_end(self):
        x = _line(-25, tail_amp=1.0)
        cut = x[:1600 + int(1.7 * vm.SR)]  ## stops mid-syllable, still loud
        self.assertIn("loud end", ps.screen(self.wav("cut.wav", cut), "Fall back.")["short"])
        self.assertIn("loud start", ps.screen(self.wav("cut0.wav", x[1600 + 800:]), "Fall back.")["short"])

    def test_pauses(self):
        one = vm._voice(lambda t: 150 - 20 * t, 1.0)
        two = vm._voice(lambda t: 140 - 30 * t, 1.0)
        none = self.wav("none.wav", [0] * 1600 + one + [0] * 320 + two + [0] * 3200)
        long = self.wav("long.wav", [0] * 1600 + one + [0] * 16000 + two + [0] * 3200)
        good = self.wav("good.wav", [0] * 1600 + one + [0] * 6000 + two + [0] * 3200)
        text = "Steady now. Hold the line."
        self.assertIn("no pause", ps.screen(none, text)["short"])
        self.assertIn("long pause", ps.screen(long, text)["short"])
        self.assertFalse({"no pause", "long pause"} & set(ps.screen(good, text)["short"]))
        self.assertNotIn("no pause", ps.screen(none, "Steady now and hold the line.")["short"], "one sentence: no pause wanted")

    def test_a_broken_file_is_flagged_not_dropped(self):
        p = os.path.join(self.d, "bad.mp3")
        with open(p, "wb") as f:
            f.write(b"not audio")
        r = ps.screen(p, "Hold.")
        self.assertEqual(r["short"], ["unreadable"])
        self.assertEqual([x["file"] for x in ps.order([r, ps.screen(self.wav("ok.wav", _line(-25)), "Hold.")])][-1], p)


class Words(Fixture):
    def test_direction_is_not_words(self):
        self.assertEqual(ps.word_diff("They are exactly where I expected. Strike!", "They are exactly where I expected... *Strike*."), [])
        self.assertEqual(ps.word_diff("Of all the rotten luck, those odds were OURS.", "Of all the rotten luck. Those odds were ours."), [])

    def test_the_differing_words_are_named(self):
        self.assertEqual(ps.word_diff("Those odds were mine.", "Those odds were ours."), ['said "mine" for "ours"'])
        self.assertEqual(ps.word_diff("The land fallen.", "The land has fallen."), ['missing "has"'])
        self.assertEqual(ps.word_diff("Viceroy Isolde, fly my banner.", "Viceroy Ysolde, fly my banner."), [], "a name spelt as heard")
        self.assertEqual(ps.word_diff("Pour me a drink. I'm done, we won't stay.", "Pour me a drink. I am done, we will not stay."), [], "contractions")

    def test_the_transcript_is_cached_by_the_file(self):
        p = self.wav("ok.wav", _line(-25))
        calls = []

        def post(path):
            calls.append(path)
            return "Fall back in bad order."
        cache = os.path.join(self.d, "cache")
        r1 = ps.screen(p, "Fall back in good order.", True, cache, post)
        r2 = ps.screen(p, "Fall back in good order.", True, cache, post)
        self.assertEqual(len(calls), 1, "the second screen reads the cache")
        self.assertEqual(r1["word_diff"], ['said "bad" for "good"'])
        self.assertEqual(r2["word_diff"], r1["word_diff"])
        self.assertTrue(r1["chip"].startswith(ps.FLAG) and "bad" in r1["chip"])

    def test_words_are_opt_in(self):
        p = self.wav("ok.wav", _line(-25))
        r = ps.screen(p, "Something else entirely.", False, os.path.join(self.d, "c"), lambda _p: self.fail("no call without --words"))
        self.assertIsNone(r["transcript"])


class Batch(Fixture):
    def test_flags_go_on_the_chips_and_flagged_takes_last(self):
        os.makedirs(os.path.join(self.d, "b"))
        b = os.path.join(self.d, "b")
        good = self.wav("b/a_t1.wav", _line(-25))
        bad = self.wav("b/a_t2.wav", [max(-32767, min(32767, 4 * v)) for v in _line(-25)])
        good2 = self.wav("b/a_t3.wav", _line(-25))
        with open(os.path.join(b, "batch.json"), "w") as f:
            json.dump({"batch": "t", "items": [{"id": "x.a", "kind": "audio", "text": "Fall back in good order.", "file": "a_t1.wav",
                                            "takes": ["a_t2.wav", "a_t3.wav"],
                                                "meta": {"take_info": {"a_t2.wav": "falls 3.1 st"}}}]}, f)
        got = ps.annotate_batch(b)
        got2 = ps.annotate_batch(b)  ## run again: it replaces its own words
        self.assertEqual(got, got2)
        with open(os.path.join(b, "batch.json")) as f:
            item = json.load(f)["items"][0]
        info = item["meta"]["take_info"]
        self.assertTrue(info["a_t2.wav"].startswith(ps.FLAG + " clips"), info)
        self.assertEqual(info["a_t2.wav"].count(ps.FLAG), 1)
        self.assertTrue(info["a_t2.wav"].endswith("· falls 3.1 st"), "the generator's own words are kept")
        self.assertNotIn("a_t1.wav", info)
        self.assertEqual(item["file"], "a_t1.wav", "nothing dropped, the item's own file stays first")
        self.assertEqual(item["takes"], ["a_t3.wav", "a_t2.wav"], "flagged last")
        self.assertEqual(item["meta"]["prescreen"]["a_t1.wav"], [])
        self.assertTrue(item["meta"]["prescreen"]["a_t2.wav"][0].startswith("clips"))
        self.assertTrue(os.path.exists(bad) and os.path.exists(good) and os.path.exists(good2))


if __name__ == "__main__":
    unittest.main(verbosity=1)
