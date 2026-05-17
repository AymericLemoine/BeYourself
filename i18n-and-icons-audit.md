# BeYourself — i18n + Icons / Images Audit

> Auto-generated audit of every user-facing string + every image/icon
> referenced in the app. Two purposes:
> 1. Drive a French → English translation pass.
> 2. List every icon/image identifier so they can be imported into Figma
>    (SF Symbols by name, bundled assets by their `Image("…")` key, remote
>    URLs by their picsum seed).

---

## Part 1 — Strings (FR → suggested EN)

Each row carries the source location so the same key can be replaced in
both languages without losing context.

### 1.1 Tab Bar

[BRTab.swift](Packages/DesignSystem/Sources/DesignSystem/Components/BRTab/BRTab.swift) — labels under each tab icon.

| FR | EN (suggested) | Location |
|---|---|---|
| `Accueil` | `Home` | `BRTab.title` `.home` |
| `Amis` | `Friends` | `BRTab.title` `.friends` |
| `Memories` | `Memories` | `BRTab.title` `.memories` |
| `Profil` | `Profile` | `BRTab.title` `.profile` |

### 1.2 Feed home (Mes Amis)

[FeedView.swift](BeYourself/Features/Feed/FeedView.swift)

| FR | EN (suggested) | Location |
|---|---|---|
| `BeReal.` | `BeReal.` *(brand — keep)* | nav title L36 |
| `Mes Amis` | `My Friends` | feed tab L68 |
| `Amis d'Amis` | `Friends of Friends` | feed tab L77 |
| `Pas encore de BeReal` | `No BeReals yet` | empty state L114 |
| `Les BeReals de tes amis arrivent dès qu'ils publient.` | `Your friends' BeReals will appear as soon as they post.` | empty state L117 |
| `Quelque chose s'est mal passé` | `Something went wrong` | error state L129 |

### 1.3 Placeholder views

| FR | EN (suggested) | Location |
|---|---|---|
| `Amis` | `Friends` | [FriendsView.swift](BeYourself/Features/Friends/FriendsView.swift) L9 |
| `Memories` | `Memories` | [MemoriesView.swift](BeYourself/Features/Memories/MemoriesView.swift) L9 |
| `Profil` | `Profile` | [ProfileView.swift](BeYourself/Features/Profile/ProfileView.swift) L9 |

### 1.4 Publish flow

[PublishView.swift](BeYourself/Features/Publish/PublishView.swift)

| FR | EN (suggested) | Location |
|---|---|---|
| `BeReal.` | `BeReal.` *(brand)* | nav title L40 |
| `ENVOYER` | `SEND` | CTA L149 |

[BRVibePickerSheet.swift](Packages/DesignSystem/Sources/DesignSystem/Components/BRVibePickerSheet/BRVibePickerSheet.swift)

| FR | EN (suggested) | Location |
|---|---|---|
| `Choisis une vibe` | `Pick a vibe` | sheet title L58 |

[BRVibePill.swift](Packages/DesignSystem/Sources/DesignSystem/Components/BRVibePill/BRVibePill.swift)

| FR | EN (suggested) | Location |
|---|---|---|
| `Vibe` | `Vibe` *(keep — already neutral)* | pill fallback L32 |

### 1.5 Vibe Room

[VibeRoomView.swift](BeYourself/Features/VibeRoom/VibeRoomView.swift)

| FR | EN (suggested) | Location |
|---|---|---|
| `… · X amis` | `… · X friends` | hero subtitle L91 |

[BRVibeRoomBanner.swift](Packages/DesignSystem/Sources/DesignSystem/Components/BRVibeRoomBanner/BRVibeRoomBanner.swift)

| FR | EN (suggested) | Location |
|---|---|---|
| `Un emoji que tout le monde reçoit` | `An emoji everyone receives` | subtitle L29 |
| `Envoyer` | `Send` | CTA L52 |

[BRVibeChatButton.swift](Packages/DesignSystem/Sources/DesignSystem/Components/BRVibeChatButton/BRVibeChatButton.swift) — accessibility only.

| FR | EN (suggested) | Location |
|---|---|---|
| `Chat X` | `X chat` | a11y label L40 |
| `X messages non lus` | `X unread messages` | a11y value L41 |
| `Aucun message non lu` | `No unread messages` | a11y value L41 |

[BRMultiBadgePill.swift](Packages/DesignSystem/Sources/DesignSystem/Components/BRMultiBadgePill/BRMultiBadgePill.swift) — accessibility only.

| FR | EN (suggested) | Location |
|---|---|---|
| `X BeReals dans cette vibe` | `X BeReals in this vibe` | a11y label L41 |

### 1.6 Chat 1:1

[Chat1to1View.swift](BeYourself/Features/Chat/Chat1to1View.swift)

| FR | EN (suggested) | Location |
|---|---|---|
| `depuis la Room X` | `from the X Room` | vibe pill L82 |
| `Impossible de charger la conversation` | `Couldn't load this conversation` | error state L120 |
| `Aucun message` | `No messages` | empty state L165 |
| `Vous partagez la vibe X — dis bonjour 👋` | `You share the X vibe — say hi 👋` | empty subtitle L168 |

[BRChatInputBar.swift](Packages/DesignSystem/Sources/DesignSystem/Components/BRChatInputBar/BRChatInputBar.swift)

| FR | EN (suggested) | Location |
|---|---|---|
| `Message éphémère…` | `Ephemeral message…` | input placeholder L108 |

### 1.7 Vibe enum (FR labels for the 8 vibes)

[Vibe.swift](Packages/Models/Sources/Models/Vibe.swift) — these drive cells, pills, cards, room screens.

> Rebrand note: the leaf/mint vibe (was `.chill`) is now `.evasion` — *vacation
> / getaway* feel. The couch/pink vibe (was `.mou`) is now `.chill` — *cozy /
> at-home chill* feel. All attributes (color, emoji, SF Symbol, subtitle,
> banner title) follow the case they're attached to.

#### displayName

| FR | EN (suggested) | Location |
|---|---|---|
| `Evasion` | `Getaway` *(alt: keep `Evasion` — same in both)* | `.evasion` L23 |
| `Hype` | `Hype` *(keep)* | `.hype` L24 |
| `Focus` | `Focus` *(keep)* | `.focus` L25 |
| `Chill` | `Chill` *(keep)* | `.chill` L26 |
| `Drôle` | `Funny` | `.drole` L27 |
| `Mélancolie` | `Melancholy` | `.melancolie` L28 |
| `Inspiré` | `Inspired` | `.inspire` L29 |
| `Random` | `Random` *(keep)* | `.random` L30 |

#### subtitle

| FR | EN (suggested) | Location |
|---|---|---|
| `Une parenthèse posée` | `A laid-back moment` | `.evasion` L51 |
| `L'ambiance monte` | `The vibe is rising` | `.hype` L52 |
| `On lâche rien` | `Locked in` | `.focus` L53 |
| `Mode canapé activé` | `Couch mode on` | `.chill` L54 |
| `Fous rires en série` | `Endless laughs` | `.drole` L55 |
| `Une journée plus douce` | `A softer kind of day` *(matches Care-Mode spec wording)* | `.melancolie` L56 |
| `Les idées fusent` | `Ideas are flowing` | `.inspire` L57 |
| `Aujourd'hui c'est l'inconnu` | `Today's a mystery` | `.random` L58 |

#### bannerTitle (Vibe Room top banner)

| FR | EN (suggested) | Location |
|---|---|---|
| `Envoie une vibe au groupe` | `Send a vibe to the group` | `.evasion` L104 / `.drole` L108 |
| `Envoie de l'énergie au groupe` | `Send energy to the group` | `.hype` L105 |
| `Encourage le groupe` | `Cheer the group on` | `.focus` L106 |
| `Partage la flemme` | `Share the lazy mood` | `.chill` L107 |
| `Envoie un peu de soutien` | `Send some support` | `.melancolie` L109 |
| `Envoie une étincelle au groupe` | `Send a spark to the group` | `.inspire` L110 |
| `Lance une vibe au groupe` | `Drop a vibe to the group` | `.random` L111 |

### 1.8 Audience

[Audience.swift](Packages/Models/Sources/Models/Audience.swift)

| FR | EN (suggested) | Location |
|---|---|---|
| `Tout le monde` | `Everyone` | `.everyone` L17 |
| `Mes Amis` | `My Friends` | `.friends` L18 |

### 1.9 Banner variants

[BRBannerVariant.swift](Packages/DesignSystem/Sources/DesignSystem/Components/BRBanner/BRBannerVariant.swift)

| FR | EN (suggested) | Location |
|---|---|---|
| `Active les notifications pour ne rien manquer.` | `Turn on notifications so you don't miss anything.` | alert L20 |
| `Découvre la vibe de tes amis en publiant un BeReal.` | `Discover your friends' vibes by posting a BeReal.` | vibeAnnouncement L21 |
| `Activer` | `Turn on` | alert CTA L28 |
| `Publier` | `Post` | vibeAnnouncement CTA L29 |

### 1.10 Relative timestamps

[Date+RelativeFR.swift](BeYourself/Extensions/Date+RelativeFR.swift) — rendered in the feed post header.

| FR | EN (suggested) | Location |
|---|---|---|
| `À l'instant` | `Just now` | L8 |
| `Il y a X min` | `X min ago` | L10 |
| `Il y a X h` | `X h ago` | L12 |
| `Il y a X j` | `X d ago` | L14 |

> Rename suggestion: `Date+RelativeFR.swift` → `Date+Relative.swift` (or add a `relativeEN()` sibling). Localization is hardcoded in the function body; consider switching to `RelativeDateTimeFormatter` + `Locale.current` when you go bilingual.

### 1.11 Mock conversation bodies (JSON — demo-only)

[chats.json](Packages/API/Sources/API/Resources/MockData/chats.json) — Marie thread (Chill room).

| FR | EN (suggested) |
|---|---|
| `Vous partagez la même vibe.` | `You share the same vibe.` |
| `Bro le café d'aujourd'hui était insane` | `Bro today's coffee was insane` |
| `Trop, et tu es chez qui là ?` | `For real — whose place are you at?` |
| `aha énormeee 😂` | `haha sooo good 😂` |

Ana thread (Mélancolie room).

| FR | EN (suggested) |
|---|---|
| `Journée chargée mais ça va.` | `Busy day but I'm hanging in there.` |
| `Merci ❤️` | `Thanks ❤️` |

### 1.12 Mock comments (JSON — demo-only)

[feed.json](Packages/API/Sources/API/Resources/MockData/feed.json)

| FR | EN (suggested) |
|---|---|
| `courage 💪` | `you got this 💪` |
| `same, deadline lundi` | `same, Monday deadline` |

### 1.13 Native emojis driven by `Vibe` (no translation needed)

| Vibe | `emoji` (identity, shown in cells/pills) | `bannerEmoji` (intention, shown in banner) |
|---|---|---|
| Evasion | 🌿 | 🍃 |
| Hype | ⚡ | 🔥 |
| Focus | 🎯 | 💪 |
| Chill | 🛋️ | 🛏️ |
| Drôle | 😂 | 😆 |
| Mélancolie | 🌧️ | 🤍 |
| Inspiré | ✨ | ✨ |
| Random | 🎲 | 🎲 |

These are emoji characters — they're locale-independent and don't need translation. They're hardcoded in [Vibe.swift](Packages/Models/Sources/Models/Vibe.swift) L36–98.

---

## Part 2 — Icons & Images inventory

### 2.1 SF Symbols (renderable via `Image(systemName:)`)

Every icon below is an Apple-provided SF Symbol. In **Figma**, you can:
- Open the **SF Symbols** app on macOS (free), search by the name in the *Symbol* column, copy as SVG, and paste into Figma; **or**
- Use the [SF Symbols Importer plugin](https://www.figma.com/community/plugin/843461159747178978/SF-Symbols) and search the name verbatim.

| SF Symbol | Where it's used in code | Surface |
|---|---|---|
| `house.fill` | [BRTab.swift](Packages/DesignSystem/Sources/DesignSystem/Components/BRTab/BRTab.swift) `.home` | Tab bar — Home |
| `person.2.fill` | `BRTab.swift` `.friends` | Tab bar — Friends |
| `square.grid.3x3.fill` | `BRTab.swift` `.memories` | Tab bar — Memories |
| `camera.fill` | [BRTabBar.swift](Packages/DesignSystem/Sources/DesignSystem/Components/BRTab/BRTabBar.swift) L65 + [BRBannerVariant.swift](Packages/DesignSystem/Sources/DesignSystem/Components/BRBanner/BRBannerVariant.swift) L13 + [BRChatInputBar.swift](Packages/DesignSystem/Sources/DesignSystem/Components/BRChatInputBar/BRChatInputBar.swift) L73 | Center camera CTA + publish banner + chat camera button |
| `bell.fill` | [FeedView.swift](BeYourself/Features/Feed/FeedView.swift) L47 + `BRBannerVariant.swift` L12 | Feed nav bell + notifications banner |
| `paperplane.fill` | `FeedView.swift` L42 + [BRSideActionsStack.swift](Packages/DesignSystem/Sources/DesignSystem/Components/BRSideActionsStack/BRSideActionsStack.swift) L40 | Feed nav DM + post send action |
| `text.bubble` | [BRPostFeed.swift](Packages/DesignSystem/Sources/DesignSystem/Components/BRPostFeed/BRPostFeed.swift) L183 | Comments header in feed |
| `text.bubble.fill` | `BRSideActionsStack.swift` L52 | Side action — comments |
| `face.smiling.inverse` | `BRSideActionsStack.swift` L75 | Side action — realmoji picker |
| `checkmark.seal.fill` | `BRPostFeed.swift` L129 | Verified badge next to username |
| `bubble.left.and.bubble.right.fill` | [BRVibeChatButton.swift](Packages/DesignSystem/Sources/DesignSystem/Components/BRVibeChatButton/BRVibeChatButton.swift) L28 | Vibe Room — group chat button |
| `square.stack.fill` | [BRMultiBadgePill.swift](Packages/DesignSystem/Sources/DesignSystem/Components/BRMultiBadgePill/BRMultiBadgePill.swift) L25 | Vibe Room tile — multi-BeReals badge |
| `chevron.right` | [BRVibeRoomTile.swift](Packages/DesignSystem/Sources/DesignSystem/Components/BRVibeRoomTile/BRVibeRoomTile.swift) L177 | Tile chat-strip affordance |
| `chevron.left` | [Chat1to1View.swift](BeYourself/Features/Chat/Chat1to1View.swift) L44 | Chat header back button |
| `chevron.down` | [PublishView.swift](BeYourself/Features/Publish/PublishView.swift) L45 | Publish close-down |
| `ellipsis` | `Chat1to1View.swift` L46 | Chat header overflow menu |
| `xmark` | [VibeRoomView.swift](BeYourself/Features/VibeRoom/VibeRoomView.swift) L71 + `PublishView.swift` L79 | Close X (Vibe Room + Publish photo dismiss) |
| `play.fill` | `PublishView.swift` L152 | Publish send arrow |
| `arrow.up` | `BRChatInputBar.swift` L136 | Chat send button (replaces mic when draft non-empty) |
| `mic.fill` | `BRChatInputBar.swift` L124 | Chat input — voice record |
| `globe` | [Audience.swift](Packages/Models/Sources/Models/Audience.swift) `.everyone` | Publish audience pill (public) |
| `lock.fill` | `Audience.swift` `.friends` | Publish audience pill (friends-only) |
| `person.fill.badge.plus` | `PublishView.swift` L88 | Publish — add tag (decorative, V1 stub) |

#### Vibe-specific SF Symbols (driven by `Vibe.systemSymbol` + `Vibe.bannerSystemSymbol`)

Used by [BRVibeIcon.swift](Packages/DesignSystem/Sources/DesignSystem/Components/BRVibeIcon/BRVibeIcon.swift) — two "kinds" per vibe:

| Vibe | `systemSymbol` (identity) | `bannerSystemSymbol` (banner intention) |
|---|---|---|
| Evasion | `leaf.fill` | `leaf` |
| Hype | `bolt.fill` | `flame.fill` |
| Focus | `target` | `hand.thumbsup.fill` |
| Chill | `bed.double.fill` | `bed.double` |
| Drôle | `face.smiling.inverse` | `face.smiling` |
| Mélancolie | `cloud.rain.fill` | `heart.fill` |
| Inspiré | `sparkles` | `sparkles` |
| Random | `die.face.5` | `die.face.5` |

Source: [Vibe.swift](Packages/Models/Sources/Models/Vibe.swift) L118–143.

### 2.2 Bundled illustrations (asset catalog)

Shipped inside `Packages/DesignSystem/Sources/DesignSystem/Resources/Illustrations.xcassets`. Loaded with `Image("<key>", bundle: DesignSystemBundle.bundle)`.

| Key | Currently used? | Where in code |
|---|---|---|
| `BeReal/Back` | ✅ | [PublishView.swift](BeYourself/Features/Publish/PublishView.swift) L63 — placeholder photo on publish |
| `BeReal/Front` | ✅ | `PublishView.swift` L68 — placeholder PIP on publish |
| `Avatar/Marie`, `Avatar/Lena`, `Avatar/Paul`, `Avatar/Rio`, `Avatar/Samir`, `Avatar/Thomas` | ❌ | shipped but never referenced; could replace picsum avatars |
| `Feed/Beach_back`, `Feed/Beach_front` | ❌ | shipped but unused |
| `Vibe/Marie_back`, `Vibe/Lena_back`, `Vibe/Paul_back`, `Vibe/Rio_back`, `Vibe/Samir_back`, `Vibe/Thomas_back` | ❌ | shipped but unused — were probably meant for the Vibe Room grid; today the grid pulls picsum |

> Recommendation: either start using the `Vibe/<name>_back` set in the Vibe Room tile (real per-friend photos, no network dependency), or drop them from the catalog.

### 2.3 Remote images (picsum)

Every URL the app loads at runtime, grouped by surface. All are `picsum.photos` seeds — stable + free + work in Figma's "Insert image from URL" plugin.

#### Avatars (72×72)

| URL | Subject | Used by |
|---|---|---|
| `https://picsum.photos/seed/anyme-avatar/72/72` | Me (current user) | Tab bar profile avatar, mock me.json |
| `https://picsum.photos/seed/marie-avatar/72/72` | Marie | feed + friends_bereals + vibe rooms |
| `https://picsum.photos/seed/thomas-avatar/72/72` | Thomas | friends_bereals |
| `https://picsum.photos/seed/lena-avatar/72/72` | Lena | friends_bereals |
| `https://picsum.photos/seed/rio-avatar/72/72` | Rio | friends_bereals |
| `https://picsum.photos/seed/paul-avatar/72/72` | Paul | friends_bereals |
| `https://picsum.photos/seed/jules-avatar/72/72` | Jules | friends_bereals |
| `https://picsum.photos/seed/ana-avatar/72/72` | Ana | friends_bereals |
| `https://picsum.photos/seed/noa-avatar/72/72` | Noa | friends_bereals |
| *(no avatar)* | Samir | uses initial fallback `S` / green palette |
| *(no avatar)* | Kai | uses initial fallback `K` / orange palette |

#### Vibe Room photos (600×800 back + 200×280 PIP)

One pair per friend per vibe-room contribution:

| Friend | Back URL | PIP URL |
|---|---|---|
| Marie (Chill, BeReal du jour) | `…/seed/marie-photo/600/800` | `…/seed/marie-pip/200/280` |
| Marie (Chill, Bonus 1) | `…/seed/marie-bonus1/600/800` | `…/seed/marie-bonus1-pip/200/280` |
| Marie (Chill, Bonus 2) | `…/seed/marie-bonus2/600/800` | `…/seed/marie-bonus2-pip/200/280` |
| Thomas | `…/seed/thomas-photo/600/800` | `…/seed/thomas-pip/200/280` |
| Lena | `…/seed/lena-photo/600/800` | `…/seed/lena-pip/200/280` |
| Samir | `…/seed/samir-photo/600/800` | `…/seed/samir-pip/200/280` |
| Rio | `…/seed/rio-photo/600/800` | `…/seed/rio-pip/200/280` |
| Paul | `…/seed/paul-photo/600/800` | `…/seed/paul-pip/200/280` |
| Jules | `…/seed/jules-photo/600/800` | `…/seed/jules-pip/200/280` |
| Ana | `…/seed/ana-photo/600/800` | `…/seed/ana-pip/200/280` |
| Ana (Mélancolie, Bonus 1) | `…/seed/ana-bonus1/600/800` | `…/seed/ana-bonus1-pip/200/280` |
| Kai | `…/seed/kai-photo/600/800` | `…/seed/kai-pip/200/280` |
| Noa | `…/seed/noa-photo/600/800` | `…/seed/noa-pip/200/280` |

#### Feed Posts (800×1066 back + 240×320 PIP)

Bigger size for the main feed:

| Friend | Back URL | PIP URL |
|---|---|---|
| Marie | `https://fastly.picsum.photos/id/237/200/300.jpg?hmac=…` *(custom, the puppy)* | `…/seed/marie-selfie/240/320` |
| Thomas | `…/seed/thomas-bereal/800/1066` | `…/seed/thomas-selfie/240/320` |

#### My BeReal history (800×1066 back + 240×320 PIP)

| Day | Back URL | PIP URL |
|---|---|---|
| Yesterday (2026-05-14) | `…/seed/anyme-yesterday-back/800/1066` | `…/seed/anyme-yesterday-front/240/320` |
| Two days ago (2026-05-13) | `…/seed/anyme-twodays-back/800/1066` | `…/seed/anyme-twodays-front/240/320` |
| Default for new publish (PublishViewModel stub) | `…/seed/anyme-today-back/800/1066` | `…/seed/anyme-today-front/240/320` |

#### Realmojis (48×48)

| URL | Used by |
|---|---|
| `…/seed/anyme-realmoji/48/48` | Marie's post realmoji stack |
| `…/seed/thomas-realmoji/48/48` | Marie's post realmoji stack |

### 2.4 Native emojis used as icons

In addition to the vibe emoji table above, the following emojis appear inline in code and JSON:

| Emoji | Where | Suggested treatment |
|---|---|---|
| 👋 | Chat empty state subtitle | keep |
| 💪 | feed comment (`courage 💪`) | keep |
| ❤️ | chat ana thread (`Merci ❤️`) | keep |
| 🤍 | chat ana sticker / Mélancolie banner emoji | keep |
| ☕ | chat marie sticker | keep |
| 😂 | chat marie thread | keep |
| 🌧️ | Care Mode badge (Figma — not in iOS yet) | keep |
| 🌿 / 🍃 / ⚡ / 🔥 / 🎯 / 🛋️ / 🛏️ / 😆 / ✨ / 🎲 | Vibe identity/banner emojis (see §1.13) | keep |

### 2.5 Lottie

[BRLottieView.swift](Packages/DesignSystem/Sources/DesignSystem/Components/BRLottieView.swift) is wired up as a SwiftUI wrapper for Lottie, **but no `.lottie` / `.json` animation files ship in the project today**. The doc comment references `vibe-pulse` but the asset isn't present. Either:
- Drop `BRLottieView` if no Lottie animations are planned, or
- Add the assets to `Packages/DesignSystem/Sources/DesignSystem/Resources/` and document them here.

---

## Part 3 — Strategy notes

### 3.1 i18n implementation

Once the table above is validated, the cleanest path is:

1. Move every hardcoded `Text("...")` / `return "..."` literal into a `Localizable.strings` (or `String Catalog` `.xcstrings` on iOS 17+) file with stable keys (`feed.empty.title`, `chat.empty.subtitle`, `vibe.melancolie.subtitle`, etc.).
2. Replace call sites with `Text("feed.empty.title", bundle: .module)` (or `String(localized:)` for non-UI strings).
3. Ship a `fr` and `en` strings file side by side.
4. Switch `Date+RelativeFR` to `RelativeDateTimeFormatter` so the timestamps localize automatically.

### 3.2 Importing icons into Figma

For the case-study deliverable: open the macOS SF Symbols app, search each name in §2.1, copy as SVG, and paste into a `Foundations / Icons` section in the Figma file. Name each Figma icon component exactly the SF Symbol name (`house.fill`, `bell.fill`, …) so devs can map them 1:1.
