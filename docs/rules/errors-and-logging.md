# Errors and Logging

`sealed Result<T>` is `Success(data)` or `Failure(AppFailure)`. An `AppFailure` is typed (`NetworkFailure`, `ServerFailure`, `NotFoundFailure`, `UnknownFailure`) and never holds user-facing text.

| Layer | Does |
|---|---|
| Repository | Throws, never catches |
| Service | The only place that catches, through `guardRequest` |
| Bloc | Switches on the `Result`, calls `logWarning`, stores the failure |
| Widget | Turns the failure into a plain message, with "Try again" when retrying can help |

- A failed translation still shows the original lyrics.
- No automatic retries.
- Log failures only, never lyrics or personal details. `logError` is for what nobody expected.
