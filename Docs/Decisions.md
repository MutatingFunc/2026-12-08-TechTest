# Decisions

## Architecture
- **Layering:** Each feature layer is split into `…Interface`, `…Implementation` and, where useful, `…Mocks` targets. Each layer depends only on the interface of the layer beneath it. Interfaces sit next to their implementations rather than being owned by the consumer: this is less strictly SOLID, but it is the common convention and makes code review easier.
- **Shared:** Holds cross-feature value types (`Price`, `ProductLabel`, `ProductSize`) and generic test infrastructure (`SharedMocks`). It contains no feature logic.
- **Models per layer:**
  - The Repository exposes `ProductResponse`, which mirrors the API data.
  - The Service maps it into the UI-facing `Product`, declared in `ProductsServiceInterface`. The description is rendered from HTML into `AttributedString`, and the colour name is mapped to `[Color]` swatches.
- **Errors:** Every layer uses typed throws with its own error enum: `ProductsRepositoryError`, and `ProductsServiceError` (`.offline`, which includes timeouts, or `.unavailable`).
- **Naming:** `ProductsRepositoryImplementation`, `ProductsServiceImplementation`.

## Data handling
- **Decoding:**
  - `id`, `title` and `isInStock` (on products and sizes) are required.
  - Every other field is decoded leniently into an optional. A wrong type becomes `nil`.
  - A product missing a required field is dropped and logged with `os.Logger`, and the remaining products still load.
- **Currency:** The API omits a currency, and prices are always in pounds sterling. `"GBP"` is hard-coded in the mapping, with a comment saying so.
- **Images:** `http` and `https` URLs with a host are accepted. Failures, including App Transport Security refusals, fall back to the SF Symbol `hanger` in the secondary foreground style.
- **HTML:** A lightweight renderer handles the tags this payload uses (`p`, `br`, `strong`/`b`, `a`, `span`, `div`, `meta`) plus common entities. It gives finer control over rendering than WebKit import and has no threading constraints. The conversion runs eagerly in the Service layer.
- **Colours:** Base colour words map to colours through a table. Compound names are split on `/` and `|`, with the part before `|` treated as a print name. Unknown words produce no swatch, and the colour name text always shows.

## Mocks and environments
- **Network stubbing:** `StubURLProtocol` subclasses, one per feature, are composed through `URLSessionConfiguration.protocolClasses`. Each subclass claims only its own URLs. Tests opt in to stubs explicitly with `URLSession.mock(stubbing:)`.
- **Fixture:** The Algolia payload is a `#if DEBUG` Swift raw-string literal in `ProductsRepositoryMocks`, so it can never ship in a Release build.
- **Local target:** "GymShark Local" (bundle identifier suffix `.local`) is the only target that links the mock products, and the "GymShark Local (Offline)" scheme runs it.
  - `MyApp` constructs `LocalDependencies` under `#if LOCAL`, or `LiveDependencies` otherwise.
  - Each target compiles only its own dependencies file, so a mistake in either direction fails to compile.
- **Images in Local:** A globally registered stub claims requests to `cdn.shopify.com`. It returns one of five generated images or a simulated failure, each with a 1-in-6 chance. The outcome is derived from `hashValue`, so it is stable within a run. If `AsyncImage` on iOS 26 turns out not to use the stubbed session, the fallback is an image view in ProductsUI that loads through an injected `URLSession`.
- **Previews:** ProductsUI previews use a `ProductsServiceMocks` target, so the UI never depends on implementations.

## Process
- Tests are written before the implementation. There are no separate red commits.
- The `HTMLRenderer` and `ColourParser` are unit-tested through `@testable import`, with parameterised tables, alongside service-level mapping tests.
- The test plan is managed by Jamie.
