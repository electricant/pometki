# Le pometki di Paolo

A weekly curiosity column, published as an RSS feed at
<https://electricant.github.io/pometki/feed.xml> and as posts on the
Telegram channel <https://t.me/+pm5yqpHBmiFjYTI8>.

[![Publish](https://github.com/electricant/pometki/actions/workflows/publish.yml/badge.svg?branch=master)](https://github.com/electricant/pometki/actions/workflows/publish.yml)

## Layout

- `drafts/`: work in progress, never published.
- `posts/`: published posts, named `YYYY-MM-DD-slug.md`. The date is the day
  the post goes out; it is shown in the feed and sets the order of the posts.
  The date must be followed by `-`, not by `_` or any other character: a file
  in `posts/` named otherwise stops every run, without sending anything, until
  it is renamed. `--check` reports it.
- `images/`: pictures, referenced from posts as `../images/name.jpg`.
- `build.py`: builds `_site/` (the feed and the images) and sends posts to
  Telegram.
- `.github/workflows/publish.yml`: runs on every push to `master` and every
  day at 05:58 UTC.

## Post format

Text is written in markdown. Each page must begin with a `# Title` line.
Images are written as `![description](../images/name.jpg)`. The first image
becomes the photo of the Telegram message, whose caption is limited to 1024
characters (4096 for posts without an image). On Telegram, headings become
bold, lists become bullet lines, and quotes, code blocks and line breaks (a line
ending with two spaces) are kept. Tables and further images are reduced to plain
text or dropped, and so are nested lists, which are not supported yet. A bullet
list and a numbered list must be separated by a line of text, or they merge.

## Publishing

1. Write in `drafts/` and check the result in the GitHub preview.
2. Move it into `posts/` with the date it should go out:
   `git mv drafts/slug.md posts/YYYY-MM-DD-slug.md`
   (in the GitHub web editor, rename the file to `../posts/YYYY-MM-DD-slug.md`).
3. Commit and push to `master`. A post dated today or earlier is sent right
   away. A post with a later date waits: the daily run at 05:58 UTC (06:58 in
   Rome, 07:58 in summer) sends it on its date. Until then it is not in the
   feed either. GitHub can start the daily run some minutes late, and
   occasionally skips it: the post then goes out with the next run.

The feed on the site is the record of the posts that have gone out: each run
sends the posts whose date has come and that are not in
<https://electricant.github.io/pometki/feed.xml>, then deploys a feed that
includes them. So:

- To postpone or cancel a post that has not gone out, change its date or move
  it back to `drafts/`.
- Once a post has gone out, do not rename it, change its date or remove it
  from `posts/`. A post that is not in the feed counts as new: if it comes
  back, under any name, it is sent again. Only a rename made within a single
  push is caught: if the title is unchanged, the workflow stops with an error.
- Editing a post that has gone out changes the feed, not the Telegram message.
- If a post cannot be sent, the run fails and the next one tries again.
  Re-running a failed run is safe, and "Run workflow" in the Actions tab
  starts a run without a push.
- A run that starts less than 11 minutes after a deploy sends and deploys
  nothing, since the site can still serve the old feed. It ends green, with a
  warning saying when to run the workflow again; otherwise the next run does
  it. No email comes for it, so a post due that day waits for the next run.
- GitHub pauses the daily run after 60 days without commits. To resume it,
  enable the workflow again in the Actions tab.

## Local build

    python3 build.py
    python3 build.py --check drafts/slug.md
    DRY_RUN=1 python3 build.py --post posts/YYYY-MM-DD-slug.md
    DRY_RUN=1 python3 build.py --publish

`python3 build.py` builds the posts whose date has come. `--check` works on
drafts and published posts and never sends anything; for a file in `posts/`
it also checks the name. `DRY_RUN=1` prints the
full Telegram request instead of sending it; with `--publish` it reads the
feed on the site and shows what a run would send now. Do not use `--post`
without `DRY_RUN`: a post sent that way is not recorded in the feed, so the
workflow sends it again.
