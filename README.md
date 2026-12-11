# English Talk — 영어회화

English conversation app for students. 60 topics × 30 sentences = 1,800 sentences.

## How to run

- Open `index.html` in a browser, or serve the folder with GitHub Pages.
- The app loads `data/topics.json` and `data/sentences.json`.
- Audio files are expected at `audio/sarah-0.8/<topic-slug>/<topic-slug>-<nn>.mp3` (for example `audio/sarah-0.8/at-the-hotel/at-the-hotel-02.mp3`).
- Audio is **not** included in this text snapshot. The 1,800 MP3s (about 35 MB, binary) need a separate upload route.

## Voice

Kokoro Sarah (`af_sarah`), speed 0.8. Pre-generated MP3s. The sample was checked: "a" sounds like a weak "어", not "에이", and pacing is consistent.

## App design

- 60 round topic icons, English titles, Korean translation behind the "해석" button.
- 6 menus per topic: 구문 연습 (phrase practice, main), 스피킹 게임, 읽기 체크, 듣기 매칭 게임, 문장 퀴즈, 롤플레이.
- Speaking and reading checks always show a Pass button, even when similarity is low. Pass is not a failure.
- When a student logs in, the next topic appears at the top as an "이어서 하기" card with a large Start button.
- No timer and no time-related text on screen.

## Data and backend

- `data/sentences.json` — 1,800 sentences (English + Korean translation).
- `data/topics.json` — 60 topics.
- `supabase-schema.sql` — Supabase schema for the `english-talk` project (Seoul, https://szyxhmxbckmhfgzilgtj.supabase.co): tables `topics`, `sentences`, `students`, `progress`.
- Admin login uses ID `admin` via Supabase Auth (mapped to the admin email behind the scenes). Admin creates student IDs and can preview the student screen without saving progress.
