# cv_web

A new Flutter project.
Link: [https://mariohg23.github.io/webCvMario/](https://mariohg23.github.io/webCvMario/)

--

## How it works

This flutter-web works by reading the data of the cv_data.json, which could be easily modified by the user, so it helps to maintain it up to date.

By Using GitHub Actions, each push to main branch triggers a pipeline that executes -flutter analyze- and -flutter test-, if something goes wrong, it blocks the deploytment.

--

## How can you use it.

1. Fork this repository to your own GitHub account.
2. Select GitHub Actions, and select Source in Pages.
3. Change data on cv_data.json, the parameter --base-href"/(...)" on .github/workflows/deploy.yml and the PDF on /web.
4. Commit and push to main, GitHub Actions will autommatically finish the job for you.

