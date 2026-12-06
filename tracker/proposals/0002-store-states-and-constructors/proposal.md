# Change proposal: store states and constructors

**Date:** 2026-12-06
**Target:** the template's `CLAUDE.md`, Required patterns → UI feature (and the known gaps)

## Before

```markdown
- `XStore extends ChangeNotifier implements ValueListenable<XStoreState>`, with a **sealed** `XStoreState` and a factory constructor per state (`HomeStore`, `ShortenHistoryStore`).
...
- `XPage` is a `StatefulWidget` that calls `controller.init()` in a post-frame callback, then switches exhaustively over the state (`ValueListenableBuilder` / `ListenableBuilder`), one component per state (`shorten_history_<state>_component.dart`).
```

Nothing said what a state is for, which state a store starts in, or what a constructor may do.

## After

```markdown
- `XStore extends ChangeNotifier implements ValueListenable<XStoreState>`, with a **sealed** `XStoreState` and a factory constructor per state (`ShortenHistoryStore`).
- **A state is a screen, not a variant** (the Cubit pattern, without the package). Each state is one distinct thing the page shows, paired with its own component (`shorten_history_<state>_component.dart`): `initial`, `loading`, `empty`, `success`, `failure`, plus a domain state only when the page truly looks different (`invalidParams`). Data lives only in the state where it exists (`success(List<X> items)`), so nothing is `late` or nullable waiting for a load: "items is null" can't happen. Never split one screen into several states that build the same component with small changes (`successSaving`, `editing`, `loadingMore`): that difference is data inside the state (`isSaving`, a mode enum) or a nested store. Two states that build the same component are one state.
- **A store with states always starts in `initial`** (`XStoreState _state = XStoreState.initial();`), the page before the controller has acted: an empty form, or a blank frame on a page that loads on open. Only the controller moves it on (`init()` → `loading` → `success` / `empty` / `failure`).
- **Plain fields sit next to the states** (MobX-style observable fields with `notifyListeners`, without the package) for what exists whatever the state is: the selected tab, a filter, form controllers. A value that only exists once loaded goes in its state instead. A page with a single screen has fields only, no sealed state: don't invent `initial` / `success` just to have a pair; add the sealed state when a second screen appears.
- **Constructors run no logic**, in any class (stores, controllers, routes, repositories, datasources, widgets): they only assign fields and create the objects the class owns in field initializers (a store's `TextEditingController`). No loading, I/O, subscriptions, listeners, `init()` calls, computation or branching; that starts in an explicit method (`controller.init()`, called by the page after the first frame).
...
- `XPage` is a `StatefulWidget` that calls `controller.init()` in a post-frame callback, then switches exhaustively over the state (`ValueListenableBuilder` / `ListenableBuilder`): one component per state, one state per component.
```

## Why

**The intent.** A store's sealed state is the list of screens a page can be
in, and the page's exhaustive `switch` pairs each one with its component:
initial ↔ initial component, loading ↔ loading component, success ↔ success
component, and so on. Reading the state type should tell you every screen the
page has. Everything that varies *within* a screen (a saving flag, a
selected tab, a mode) is data in that state, or in a nested store.

**What went wrong.** The harness said "a factory constructor per state" and
"one component per state", but never what a state *is*. Agents read that as
"a state per situation" and produced stores with two or three states that
build the same page with minor differences (a success, a success-while-saving,
a success-while-editing), each switch arm calling the same component with a
different flag. The states stopped mapping to screens, the switch stopped
documenting the page, and every new flag multiplied the states.

**Initial state.** With no rule, stores started wherever was convenient: the
template's own `HomeStore` starts in `success` (meaning "the form is ready")
and `SplashStore` in `loading`. So "success" meant different things in
different stores, and a store's state before `init()` couldn't be relied on.
Starting every store in `initial` makes the first frame explicit and leaves
every transition to the controller.

**Constructors.** Nothing forbade work in constructors, so stores, routes and
controllers started loads, subscriptions and listeners while being built.
That hides side effects in object creation, runs them again whenever the
object is rebuilt, and makes classes hard to construct in tests. Construction
only wires; work starts in a named method the caller chooses to call.

**Not every page needs states** (refinement, 2026-12-06, from the user: "if
a page has no purpose of having state pairs, then it can go with the store and
not have a state"). The pairing rule is about pages that really have several
screens. A page with one screen still keeps everything in its store (0001),
but as plain fields, without a sealed state; forcing `initial` / `success` on
it would recreate the meaningless states this proposal removes.

**Why states at all** (refinement, 2026-12-06). The sealed state is not
there to label screens for its own sake: it makes impossible combinations
unrepresentable. Loaded data exists only inside `success`, so the page never
holds a `late` or nullable field waiting for a load, and a "result is null"
bug can't be written. That doesn't forbid plain fields: a store can have
states *and* fields (Cubit for what depends on loading, MobX-style fields for
what exists regardless), or only fields when the page has one screen. The
pattern names are there because agents already know them; "without the
package" keeps them from adding `flutter_bloc` / `mobx` or their idioms.

**Known gaps in the template after this change:** `HomeStore` starts in
`success` (its idle form is `initial`); `SplashStore` starts in `loading` and
has no `initial`.
