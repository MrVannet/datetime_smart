# Publishing

For maintainers. CI never publishes.

## Before the first release

- [ ] Make the GitHub repository public. The pub.dev page links to it, and the
      README loads its image and guides from the `main` branch.
- [ ] Merge the release branch into `main`.
- [ ] Check that the name is still free:
      `https://pub.dev/packages/datetime_smart` should show no package.
- [ ] Decide which Google account, or verified publisher, will own the package.

## Every release

1. Set `version` in `pubspec.yaml`, and in the example's About screen.
2. Describe the changes in `CHANGELOG.md`.
3. Run the checks:

   ```bash
   dart format --output=none --set-exit-if-changed lib test example/lib example/test example/tool example/integration_test
   flutter analyze
   flutter test
   (cd example && flutter analyze && flutter test)
   flutter pub publish --dry-run
   ```

4. Commit, and wait for CI to pass.
5. Publish:

   ```bash
   flutter pub publish
   ```

6. Tag the commit:

   ```bash
   git tag v0.0.1
   git push origin v0.0.1
   ```

**Publishing cannot be undone.** A version can be retracted within seven days,
but it is never deleted, and its number cannot be used again.
