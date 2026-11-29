# Practice 13 — Where Things Go

## Level 1
lib/ already followed the feature-first layout from Practice 12, so the remaining moves were UserTile and OfflineBanner into features/users/widgets and decoupling main.dart from package:http (ApiClient now takes an optional http.Client and a token reader).