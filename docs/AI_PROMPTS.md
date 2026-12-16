# AI usage log

Every prompt used to produce this submission, in order. Prompts are verbatim (including typos).

## Prompt 1
Attached: `Assessment_Brief.pdf` (Notice 101 brief).

> read the requirments and as a senior flutter engeneer compleate the task

Result: first version of the whole codebase.

## Prompt 2
> (work on planing mode) i have some question, why you didn't used robust initilized on main call?(what if the async failed and user stack on a empty white view-bad user exprince), why did you do `static const _key = 'read_notice_ids';` hardcoded key in data layer, isn't it will be hard while maintanace if any other featured needs to read the key, why not service? why the error is handle inside module?why not certralized error? why didn't you implement mark as unread on swipe, and why api end points directly used on implementation hardcoded, why not core apiend point for centralized? what do you think best for long term projects

Result: design review. Led to the bootstrap, storage service, AppFailure, central endpoints and swipe changes.

## Prompt 3
> and right now you add a menu icon on top to show the menu of language, fail next load(once), fail next save(once), empty next load(once), why they are ?

Result: explanation of the debug/demo menu.

## Prompt 4
> no the menu icon is fine no problem, and one more think why the repository is overridden from main provider scop is centralized for the app? so will it user frindly that all my repositories are overriden from main?

Result: explanation, and the move to a per-feature DI file.

## Prompt 5
> so now you understand the projects bottomneck and the mistake in this project have, so i need them fixed, because a assignment is never ment for one single featured, it's for developer skills and how he handle things on long terms, and thoes are out of api call and real artetecture(move all of then to the debug file of core and keep core switable for read), just  so here since task have a scope what i'll do with more time their you can add for long time plan, but now achive the minimal is possible as now because here the error state is not working from the menu when i click fail next load(once), and also the next save so right now important to fixed the functional errors, so i can make sure showing the error state properly and loading and also implement the swap to unread(or add a reset button on menu so atleast i can go back to clean memory to demostrat properly the app)

Result: this version (reload-based demo states, reset, swipe toggle, architecture fixes).

## Prompt 6
> the reload error state is still not working let's do it like the riverpod providers make sure all clean when state changed, and don't wait for next api call the api(means refresh), instead call with the state change so it make sure showing the api and fail, and since you make sure the providers will be invalidate so it will make sure new state show properly, and reload means same all should be clean and it will be used for show the loading skaleton then data(right)...means this are for code reviewer so he can simply check them which keeping debug mode  ok do it

Result: debug actions are now Riverpod state (`DebugController`); notices providers watch its epoch, rebuild
clean and fetch immediately. List state became a sealed `Loading | Loaded | Failed` machine.


---

# Second AI session: review and refactor (Claude)

I uploaded the finished project and the brief, then used a second session to review it against the
brief and to plan the long-term structure. Prompts are verbatim (including typos).

## Prompt 7
Attached: `Assessment_Brief.pdf` and the project ZIP.

> read the task, any my projects, and rate this

Result: a static review against the brief. It scored the project 78/100 and listed what to fix: the broken
template `widget_test.dart`, dead files from an earlier iteration, a stale README, and the missing
screenshots and recording.

## Prompt 8
> base on the project and docs/prompt update the readme file since readme not properly updated and the zip i provided it's downloaded from github so i think readme also needs a fixed for it, and in long run i could achive all service properly, for a robust app, apiservice instead of direct dio use, same for localstorage service, and data label, model and mapper was skiped this version, usecase also skiped, 
> notices_provider.dart was created extra it will moved to dependency(core), used async notifier(from riverpod), since needed the state clear manually that's why state notifier used, async notifier keep last state on refresh,  that's why skiped, state seled class was manually created it could be created by freezed for more clean code, and check if their auto retry implemented on api fail, if not add it that it also was possible to implemented, in api service we could enfource cirtificats pinning, and so on what is best for it

Result: a corrected README (clone instead of ZIP, accurate feature list, known gaps) and a long-term
roadmap. It confirmed automatic retry is not implemented and described how to add it (GET only, backoff,
and not with the debug "fail once" switch), plus certificate pinning notes.

## Prompt 9
> provide me the .vscode file so i can hide the genarated file and 1 think i noticed `onGenerateTitle: (_) => 'app.title'.tr(),` this is hand writen code is their any way to make it genarated

Result: a `.vscode/settings.json` that hides generated files, and the `easy_localization` key generator
(`LocaleKeys`) as the way to remove string-literal keys.

## Prompt 10
Attached: the updated `lib.zip`.

> here's my updated zip i want here to introduced easy_localization genarator only so the final remainning hardcoded code can be replaced too

Result: added `core/l10n/locale_keys.g.dart` and replaced every `'section.key'.tr()` with a `LocaleKeys`
constant. The three string-built keys (filter label, category label, error subtitle) became typed `switch`
extensions. The startup error text stays plain English on purpose, because localization may be what failed.

## Prompt 11
> good, now update the prompt and read me base on this final update and this tile i'll make the last commit

Result: this log and the final README.
