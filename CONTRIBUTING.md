# Contributing to the Flutter Permission handler plugin

## What you will need

* A Linux, Mac OS X, or Windows machine (note: to run and compile iOS-specific parts you'll need access to a Mac OS X machine);
* git (used for source version control, installation instructions can be found [here](https://git-scm.com/));
* The Flutter SDK (installation instructions can be found [here](https://flutter.io/get-started/install/));
* A personal GitHub account (if you don't have one, you can sign up for free [here](https://github.com/))

## Setting up your development environment

* Fork `https://github.com/Baseflow/flutter-permission-handler` into your own GitHub account. If you already have a fork and moving to a new computer, make sure you update your fork.
* If you haven't configured your machine with an SSH key that's known to GitHub, then
  follow [GitHub's directions](https://help.github.com/articles/generating-ssh-keys/)
  to generate an SSH key.
* Clone your forked repo on your local development machine: `git clone git@github.com:<your_name_here>/flutter-permission-handler.git`
* Change into the `flutter-permission-handler` directory: `cd flutter-permission-handler`
* Add an upstream to the original repo, so that fetches from the main repository and not your clone: `git remote add upstream git@github.com:Baseflow/flutter-permission-handler.git`

## Running the example project

* Change into the example directory: `cd permission_handler/example`
* Run the App: `flutter run`

## Contribute

We really appreciate contributions via GitHub pull requests. To contribute take the following steps:

* Make sure you are up to date with the latest code on `main`:
  * `git fetch upstream`
  * `git checkout upstream/main -b <name_of_your_branch>`
* Apply your changes
* Bump the package's `version:` in `pubspec.yaml` following [semver](https://dart.dev/tools/pub/versioning) and add a matching `## x.y.z` entry, without a date, to its `CHANGELOG.md`. Pull requests that only change docs or CI skip this step.
* Verify your changes and fix potential warnings/ errors:
  * Check formatting: `dart format .`
  * Run static analyses: `flutter analyze`
  * Run unit-tests: `flutter test`
* Commit your changes: `git commit -am "<your informative commit message>"`
* Push changes to your fork: `git push origin <name_of_your_branch>`

Send us your pull request:

* Go to `https://github.com/Baseflow/flutter-permission-handler` and click the "Compare & pull request" button.

Please make sure you solved all warnings and errors reported by the static code analyses and that you fill in the full pull request template. Failing to do so will result in us asking you to fix it.

## Changes that span more than one package

Open one pull request per package. Each package has its own version and is released on its own, so maintainers need to merge and publish them one at a time. Skip any package your change does not touch.

1. `permission_handler_platform_interface`. The other packages depend on it, so it is merged and published first.
2. The platform packages: `permission_handler_android`, `permission_handler_apple`, `permission_handler_html`, `permission_handler_windows`. They do not depend on each other, so their order does not matter. If one uses something new from the platform interface, raise its `permission_handler_platform_interface` constraint to the version that added it.
3. `permission_handler`, the app-facing package. Raise its constraints to the new versions from steps 1 and 2. Check `0.x` packages in particular: `^0.2.6` does not allow `0.3.0`.

Check the constraints by hand. This repository is a pub workspace that resolves its packages from source, so CI passes even when a constraint is too low. CI only catches a constraint that excludes the version in the repository.

The only exception is a breaking version bump. The workspace cannot resolve while a constraint in another package or an example app excludes the new version, so raise those constraints in the same pull request. Change nothing else in the other packages: their version bump and changelog entry go in their own pull requests.

You can open the later pull requests while you wait, but keep them as drafts until the package they need is on pub.dev. Describe the whole change in the first pull request and link the others to it.
