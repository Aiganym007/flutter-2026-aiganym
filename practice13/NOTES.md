# Practice 13 — Where Things Go

## Level 1
lib/ already followed the feature-first layout from Practice 12, so the remaining moves were UserTile and OfflineBanner into features/users/widgets and decoupling main.dart from package:http (ApiClient now takes an optional http.Client and a token reader).

## Level 2
Before the interface, UsersModel was handed a concrete UserRepository bound to ApiClient and the disk cache. To write "NoConnection sets error" I need a repository that fails on demand, and the first line I cannot write is the arrange step: there is no way to give the model a repository that fails without a real network. Now UsersModel takes the UserRepository interface, and the test passes FakeUserRepository(fail: true).\

## Level 3
Eight tests run with no network, no disk and no clock: two for User.fromJson (real JSON of user 1; a string id throws TypeError), three for UsersModel (load, NoConnection, sorted unique cities) and three for HttpUserRepository through MockClient (404, 500, SocketException).

I broke UsersModel.load on purpose: I replaced `on ApiException catch (e) { ... }` with an empty `catch (e) {}`. One test went red:

- **Test:** `UsersModel load -> NoConnection sets error`
- **Expected:** `<Instance of 'UsersFailed'>` with `error`: `<Instance of 'NoConnectionException'>`
- **Actual:** `<Instance of 'UsersLoading'>`
- **Where:** the `expect(model.state, ...)` line in `users_model_test.dart`

Read top-down: the name says which rule broke, Expected is what the rule promises, Actual is what the model did (the error was swallowed, so the state stayed on loading forever), and the last line points to the expect. I restored the model with `git restore` and all eight tests went green again.

A unit test never touches the network, the disk or the clock: the repository tests use MockClient, the model tests use FakeUserRepository.

## Level 4
I extracted UsersErrorView, UsersEmptyState, UsersList and UsersAppBarActions from users_screen.dart into features/users/widgets/. UsersScreen.build is now about 25 lines.

A widget class can be const, has its own rebuild scope, shows up by name in DevTools and can be tested alone. A _buildHeader() method can do none of that: it rebuilds together with its parent and is invisible in the widget tree.

The widget test pumps UsersScreen with a model whose repository fails: it expects the "Offline" title and the "Retry" button, taps Retry and expects a CircularProgressIndicator. I broke it on purpose by renaming the label to "Try again": the test failed with `Expected: exactly one matching candidate, Actual: Found 0 widgets with text "Retry"`. The screen changed and something noticed.