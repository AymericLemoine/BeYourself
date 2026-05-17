# Implementation Spec — iOS Case Study

---

## 1. Publish BeReal.

### Behavior + states
- Add a new button "Vibe" in the button stack (friends, geoloc, music, ...). The buttons stack is now in vertical at the bottom right of the view
- By default the vibe button isn't selected
- When a user tap on the Vibe button, a bottom sheet appear with 8 Vibe cells (Chill, Hype, Focus, Relaxation, Funny, Melancholy, Inspired, Random) with an icon, title and subtitle
- When the user select a vibe, the bottom sheet close and the vibe button from the button stack is updated
- A BeReal. can be sent without vibe

### Data / API
Update the post BeReal. API with a new property:
`vibeId` = `Chill` | `Hype` | `Focus` | `Relaxation` | `Funny` | `Melancholy` | `Inspired` | `Random`


### Edge cases
- None as the BeReal. app have a mecanism to not fail for this key feature.

---

## 2. Vibe Pulse carousel

### Behavior + states
- Horizontal scrollView on the home feed showing one or multiple vibe card only visible for 24H
- Vibe card match your vibe with the same vibe of your friends.
- Vibe card is only displayed when **≥ 3 distinct friends** share a same vibe today.
- If a user post multiple BeReal. with multiples vibes, multiples vibe card will be shown.
- If the user didn't post any BeReal. today, a banner is showed in order to tell the user to post a BeReal.
- If no BeReal. are posted with a vibe hide the banner and the vibe card section
- Tapping a card open the associated Vibe Room.

### Data / API
- Create a new API endpoint where we will recive the data to match our vibe with our friends vibe:
"today": [
    {
      "id": "fb-001",
      "user": {
        "id": "user-marie",
        "username": "marie",
        "is_verified": false,
        "avatar": { "url": "https://picsum.photos/seed/marie-avatar/72/72", "initial": "M", "palette": "red" }
      },
      "vibe_id": "evasion",
      "posted_at": "2026-05-16T08:42:00Z",
      "photo_url": "https://picsum.photos/seed/marie-photo/600/800",
      "pip_url": "https://picsum.photos/seed/marie-pip/200/280",
      "unread_dm_count": 2
    }

- Update the user BeReal. post API endpoint with the vibe posted:
"bereals": [
    {
      "id": "mine-2026-05-14",
      "photo_url": "https://picsum.photos/seed/anyme-yesterday-back/800/1066",
      "pip_url": "https://picsum.photos/seed/anyme-yesterday-front/240/320",
      "posted_at": "2026-05-14T17:42:00Z",
      "vibe_id": "focus",
      "audience": "friends"
    },
    {
      "id": "mine-2026-05-13",
      "photo_url": "https://picsum.photos/seed/anyme-twodays-back/800/1066",
      "pip_url": "https://picsum.photos/seed/anyme-twodays-front/240/320",
      "posted_at": "2026-05-13T08:11:00Z",
      "vibe_id": "evasion",
      "audience": "everyone"
    }
  ]

### Edge cases
- A friend posts multiple BeReal. in the same vibe -> display him in 1 vibe card when **≥ 3 distinct friends** share a same vibe today.
- The user posts multiple BeReal. with the same vibe -> display him in 1 vibe card when **≥ 3 distinct friends** share a same vibe today.
- The user posts multiple BeReal. with different vibe -> display n vibe card when **≥ 3 distinct friends** share a same vibe today.
- Maximum of 8 vibes card

---

## 6. Vibe Room detail

### Behavior + states
- Can be open from the vibe card carousel
- Room available only 24H
- Display a vibe halo on the background matching the vibe color and a small title + description + how many friends in the room
- Display a vibe banner to incitate the user to send a vibe/message to the group
- Display a grid of 2 of each friends BeReal.
- If a friend have multiple BeReal, a slideshow of BeReal is presented with the number of Bonus BeReal available
- The bottom layer of the BeReal show the name of the user, how mnay messages unread and a small chevron image
- When tap in the friend grid, enter the 1:1 chat page
- Display a group chat button with the number of unread notification on the top right navigation bar. This button is meant to not be the main focus of the Vibe Room. 
- When the user tap on the group chat button, open the group chat page

### Data / API
- Already fetched by the home feed for the vibe matching (for optimisation purpose when could move the BeReal. photo url to a new endpoint)

### Edge cases
- 3-friend minimum is enforced upstream, so an empty grid isn't reachable.
- If a friend of the user create a room but the user create a room with her and other friends. This "room of her friend" can be access from the setting page (didn't implemented it in Figma or code). The user room is accessible by default from the vibe card carousel 

---

## 8. 1:1 Chat

### Behavior + states
- Entered from a vibe-room tile tap, or from the Care Mode banner. Both routes pass a `Vibe` context.
- Display ambient halo, icon and message. Same as the Vibe Room
- Empty-state UI when the friend has no scripted thread: vibe  Symbol + "No messages" + "You share the X vibe — say hi 👋".
- Messaging page, the user can send text, video, vocal and stikcers.

### to improve
- Didn't have time to create error state, empty state, stickers, video display or audio UI.

## 9. Care Mode banner

### Behavior + states
- Display a banner with your friend name + avatar + a special message and a CTA button
- Renders on the home feed **above** the publish/carousel slot when a friend have been `Melancholy` for the past 3 days
- This Care Mode is incitate user to engage with her friend to see if eveything is alright
- 2 variants: 
- if there is one friend only being too Melancholy
- If there is multiple friends being too Melancholy
- Tap on the banner to enter the 1:1 chat room.
- **Privacy contract**: the friend never sees a notification or UI cue that they're in Care Mode. The signal is invisible to them.

### Data / API
- Create a new API endpoint to fetch this data:
"friends_in_pattern": [
    {
      "user": {
        "id": "user-ana",
        "username": "ana",
        "is_verified": false,
        "avatar": { "url": "https://picsum.photos/seed/ana-avatar/72/72", "initial": "A", "palette": "red" }
      },
      "days_in_pattern": 3
    }
  ]
  Will be handle when the user open the app, or when the BeReal. 2 min notification is done

### Edge cases
- Service error -> Show nothing

---
