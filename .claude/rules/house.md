# House Style

Where good engineers disagree, this is the way we go. Disagree with a line? Delete it.

If a line here conflicts with how this codebase already works, follow the code and say so.

## Design

- **Delete before you add.** The best change removes a part.
- **No abstraction for one caller.** Copy twice, extract on the third.
- **Boring first.** Use what the stack already has before adding a dependency or a service.
- **One lever per concern.** If two settings control the same thing, remove one.

## Changes

- **One PR, one reason.** It merges to `main` alone. No stacks, no integration branches.
- **Refactor and behavior change go in separate commits,** structure first.
- **Merge, never rebase, a pushed branch.**
- **A retry, null check or wider type is a mitigation, not a fix.** Call it one and name the cause.

## Decisions

- **Write a decision down when you make it:** one page, with the options you rejected and why.

## Testing

- **Run the tests for what you changed.** The commit gate runs the full set, so do not run it twice.
