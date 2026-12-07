# Catalog area — features

One entry per feature folder (`Features/<Feature>/Commands|Queries/`): the use case, its
request, validator and handler. Overview: [overview.md](overview.md).

| Feature | Use case | Kind | Notes |
|---|---|---|---|
| `LicenceTypes` | `ListLicenceTypes` | query | every licence type by English name, inactive ones too (ADR-0050) |
| `LicenceTypes` | `SaveLicenceType` | command | create or update; both names; `active` false stops new services asking for it; an unknown id is `catalog.not_found` |
| `Banners` | `ListBanners` | query | every banner for admins, the published ones for the customer home (C07), in sort order |
| `Banners` | `SaveBanner` | command | create or update; both titles, a whole subtitle if any, an https image URL of at most 500 characters; the linked service must exist |
| `Banners` | `DeleteBanner` | command | removes a banner; `catalog.not_found` when there is none |
| `HomeLayout` | `GetHomeLayout` | query | the first seven visible tiles of the customer (C07) or partner (M15) home, sized by place: 1–2 large, 3–4 medium, 5–7 small (ADR-0046) |
| `HomeLayout` | `GetAdminHomeLayout` | query | every tile of an app in order, hidden ones too (A15, A15b); stored tiles merged with today's published services or partner screens |
| `HomeLayout` | `SaveHomeLayout` | command | replaces the order, switches and badges; unknown or repeated keys and half badges are `catalog.invalid`; does not bump the catalog version |
| `Browse` | `GetPublishedCatalog` | query | the cached published tree (C-03) |
| `Browse` | `SearchCatalog` | query | trigram search in both languages; hits under unpublished parents dropped (C08) |
| `Browse` | `GetPublishedService` | query | a published service with its published sub-services (C09) |
| `ManageCatalog` | `GetAdminCatalog` | query | everything, published or not (A03) |
| `ManageCatalog` | `SaveCategory` | command | create or update; the validator checks names and icon |
| `ManageCatalog` | `SaveService` | command | create or update in an existing category; the validator applies the service rules (D7) |
| `ManageCatalog` | `CreateSubService`, `UpdateSubService` | command | create with a first price (`initialPrice` required, reported as field `amount`); an update never changes the price |
| `Prices` | `ChangePrice` | command | inserts an immutable price version and publishes `PriceChanged` |
| `Prices` | `ListPriceHistory` | query | newest first |
| `Icons` | `ListIconLibrary` | query | the library keys every app ships (`IconLibrary.Keys`) |
| `Icons` | `UploadIcon` | command | base64 body; SVG sanitised, PNG/WebP square, 96 px or more, with alpha; stored in the public bucket and audited (`IconAdded`, ADR-0039) |
| `Icons` | `AddIconFromLink` | command | downloads an https link once through `IconFetcher`, then the same checks and storage as an upload |
| `Seed` | `SeedCatalog` | command | `migrate seed`; idempotent |

Every command except `SaveHomeLayout` bumps the catalog version and publishes `CatalogChanged` in its transaction.
