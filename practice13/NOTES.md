# Practice 13 — Where Things Go

## Level 1
lib/ already followed the feature-first layout from Practice 12, so the remaining moves were UserTile and OfflineBanner into features/users/widgets and decoupling main.dart from package:http (ApiClient now takes an optional http.Client and a token reader).

## Level 2
Before the interface, UsersModel was handed a concrete UserRepository bound to ApiClient and the disk cache. To write "NoConnection sets error" I need a repository that fails on demand, and the first line I cannot write is the arrange step: there is no way to give the model a repository that fails without a real network. Now UsersModel takes the UserRepository interface, and the test passes FakeUserRepository(fail: true).