# Changelog

## [2.0.0](https://github.com/gigly-inc/.github/compare/v1.12.0...v2.0.0) (2027-01-02)


### ⚠ BREAKING CHANGES

* remove the reusable release workflow ([#110](https://github.com/gigly-inc/.github/issues/110))

### Continuous Integration

* remove the reusable release workflow ([#110](https://github.com/gigly-inc/.github/issues/110)) ([1b7fefd](https://github.com/gigly-inc/.github/commit/1b7fefd431edb08283fe6e68d658efc333a256f3))

## [1.12.0](https://github.com/gigly-inc/.github/compare/v1.11.1...v1.12.0) (2026-12-28)


### Features

* **workflows:** check licenses in the dependency review ([#105](https://github.com/gigly-inc/.github/issues/105)) ([a75cf93](https://github.com/gigly-inc/.github/commit/a75cf93b62a837a22f7432c7f5ae3ec40db6749d))

## [1.11.1](https://github.com/gigly-inc/.github/compare/v1.11.0...v1.11.1) (2026-12-22)


### Bug Fixes

* **actions:** count only the Debian upgrades apt would install ([#100](https://github.com/gigly-inc/.github/issues/100)) ([bff1bf8](https://github.com/gigly-inc/.github/commit/bff1bf89c17b7b3834fc48401b40c256a625b5e4))

## [1.11.0](https://github.com/gigly-inc/.github/compare/v1.10.0...v1.11.0) (2026-12-22)


### Features

* **actions:** let a dispatched recovery force the OS upgrade check's rebuild ([#99](https://github.com/gigly-inc/.github/issues/99)) ([b3bcf21](https://github.com/gigly-inc/.github/commit/b3bcf218e29072786be5e35dc4477ca80db80981))
* check a commit's newest image for OS upgrades and raise base-image digests ([#97](https://github.com/gigly-inc/.github/issues/97)) ([bd51200](https://github.com/gigly-inc/.github/commit/bd512006023d4f86f938772ceee79ecdb1d1d2f6))

## [1.10.0](https://github.com/gigly-inc/.github/compare/v1.9.0...v1.10.0) (2026-12-16)


### Features

* **actions:** add an action that fails a job when a step changed the checkout ([#92](https://github.com/gigly-inc/.github/issues/92)) ([6ae8e4c](https://github.com/gigly-inc/.github/commit/6ae8e4cd20ea705dc80128959886925f8799e2b6))
* **workflows:** fail pull requests that add a dependency with a known vulnerability ([#88](https://github.com/gigly-inc/.github/issues/88)) ([494178d](https://github.com/gigly-inc/.github/commit/494178d43473df0fad756c582e8d55b1bc60df65))

## [1.9.0](https://github.com/gigly-inc/.github/compare/v1.8.0...v1.9.0) (2026-12-04)


### Features

* bump the gigly qlty source's tag through Renovate ([#82](https://github.com/gigly-inc/.github/issues/82)) ([3e74ac4](https://github.com/gigly-inc/.github/commit/3e74ac4e2a32fb9c2a17f6e5da6e9f26aab7a724))

## [1.8.0](https://github.com/gigly-inc/.github/compare/v1.7.0...v1.8.0) (2026-11-25)


### Features

* add an action that checks Dockerfiles pull images through the cache ([#77](https://github.com/gigly-inc/.github/issues/77)) ([9bf2edc](https://github.com/gigly-inc/.github/commit/9bf2edc327db950595f562bd550347dfd9dd2626))

## [1.7.0](https://github.com/gigly-inc/.github/compare/v1.6.0...v1.7.0) (2026-11-23)


### Features

* add a Renovate preset for applications ([#73](https://github.com/gigly-inc/.github/issues/73)) ([971e179](https://github.com/gigly-inc/.github/commit/971e17976a9dc3b49627ca79d68c98c5133097b6))

## [1.6.0](https://github.com/gigly-inc/.github/compare/v1.5.0...v1.6.0) (2026-11-17)


### Features

* add a qlty source that keeps this organization's actions on their tags ([#66](https://github.com/gigly-inc/.github/issues/66)) ([b3779c8](https://github.com/gigly-inc/.github/commit/b3779c8a57b99508c28c5a41886dc125dad374db))

## [1.5.0](https://github.com/gigly-inc/.github/compare/v1.4.1...v1.5.0) (2026-11-17)


### Features

* add a reusable workflow that signs an image and attests its build ([#63](https://github.com/gigly-inc/.github/issues/63)) ([5c84b4d](https://github.com/gigly-inc/.github/commit/5c84b4d41991874abece08b0956b5903d3ec6456))

## [1.4.1](https://github.com/gigly-inc/.github/compare/v1.4.0...v1.4.1) (2026-11-16)


### Bug Fixes

* **renovate:** keep [@gigly-inc](https://github.com/gigly-inc) packages out of Renovate ([#59](https://github.com/gigly-inc/.github/issues/59)) ([c1eecbd](https://github.com/gigly-inc/.github/commit/c1eecbd42eebf919c8f04eff29c36356c8208cbf))

## [1.4.0](https://github.com/gigly-inc/.github/compare/v1.3.0...v1.4.0) (2026-11-14)


### Features

* **release:** let a caller split the release pull request from the release ([#57](https://github.com/gigly-inc/.github/issues/57)) ([b349eaf](https://github.com/gigly-inc/.github/commit/b349eaf88539e4fb555a7a6595f7737d8cbb7905))

## [1.3.0](https://github.com/gigly-inc/.github/compare/v1.2.0...v1.3.0) (2026-11-14)


### Features

* **release:** release a repository's packages from a release-please manifest ([#55](https://github.com/gigly-inc/.github/issues/55)) ([b6e793f](https://github.com/gigly-inc/.github/commit/b6e793f8543dd99e4a9bc390bb152d41105b2daa))

## [1.2.0](https://github.com/gigly-inc/.github/compare/v1.1.0...v1.2.0) (2026-10-18)


### Features

* **release:** expose release-please's outputs to callers ([#48](https://github.com/gigly-inc/.github/issues/48)) ([01c10e3](https://github.com/gigly-inc/.github/commit/01c10e3504f30cdb0c19acb98f1c911fc27b5d64))

## [1.1.0](https://github.com/gigly-inc/.github/compare/v1.0.0...v1.1.0) (2026-09-30)


### Features

* **release:** declare the release secrets so callers stop inheriting all of them ([#41](https://github.com/gigly-inc/.github/issues/41)) ([e51598e](https://github.com/gigly-inc/.github/commit/e51598ee44becb0ef1c88e8d46281645c84f9f21))
* **renovate:** add an organization preset that keeps its reusable workflows on tags ([#45](https://github.com/gigly-inc/.github/issues/45)) ([5bbea78](https://github.com/gigly-inc/.github/commit/5bbea78d9a207451c94f3b289983fa72292a745a))

## 1.0.0 (2026-06-17)


### Bug Fixes

* wrap Markdown to the shared 120-char limit and align editorconfig ([#2](https://github.com/gigly-inc/.github/issues/2)) ([a4ae069](https://github.com/gigly-inc/.github/commit/a4ae0694cadb747b40c30429197a726a765301ae))
