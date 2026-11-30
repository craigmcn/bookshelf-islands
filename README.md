# Community Bookshelf

A shared reading list app built in Rails 8. Users log books they've read, rate them, and see what others are reading. Moderators and admins manage content.

Built as a learning exercise in React-in-Rails: the app aims to stay as close to out-of-the-box Rails (Hotwire/Stimulus for "snappy" page-level interactions) as possible, using React only for self-contained interaction "islands" mounted via a thin Stimulus bridge controller (see the book search form for the pattern). Companion repos `bookshelf-api` + `bookshelf-spa` explore the same domain as a Rails API + separate React SPA. See [`doc/Community Bookshelf.md`](doc/Community%20Bookshelf.md) for the full spec.

## Stack

- **Ruby** 4.0.5 / **Rails** 8.1
- **PostgreSQL**
- **Bootstrap** 5 (via cssbundling-rails + esbuild)
- **Hotwire** (Turbo + Stimulus)
- **Clearance** — authentication
- **Pundit** — authorization
- **Faraday** — Open Library API integration

## Setup

```bash
bundle install
yarn install

cp .env.example .env        # or create .env with PORT=3020
rails db:create db:migrate db:seed
bin/dev
```

Visit `http://localhost:3000`. (Or PORT defined in `.env`)

### Seed accounts

In development and test, `db:seed` creates a demo dataset: 110 users, 320 books and their readings, reviews, clubs and so on. All seed accounts use the password `correct-horse-shelf`.

| Email | Roles |
|-------|-------|
| `admin@communitybookshelf.org` | Admin, Moderator |
| `moderator@communitybookshelf.org` | Moderator |
| 108 Faker-generated members | Member (4 also Moderator) |

In production (any environment but development and test), `db:seed`, which `db:prepare` runs on a newly created database, creates only the roles. Sign up as normal, then give your account the admin role inside the app container:

```bash
bin/kamal app exec 'bin/rails runner "User.find_by!(email: %q(you@example.com)).roles << Role.find_by!(name: %q(admin))"'
```

## Roles

Roles are stored in a `roles` table with a `role_assignments` join table — users can hold multiple roles simultaneously. Admins and moderators always have member-level permissions without needing an explicit member role assignment.

| Role | Can do |
|------|--------|
| Member | Log and edit their own readings; view all books and community shelves |
| Moderator | All member permissions, plus edit/delete any book or reading; access the review moderation view at `/admin/readings` |
| Admin | Everything, including user role assignment and the admin dashboard |

Assign a role in the console:

```ruby
user = User.find_by(email: "you@example.com")
user.roles << Role.find_by(name: "admin")
```

Or via the admin dashboard at `/admin/users`.

## Auth

Clearance handles sign-up, sign-in, sign-out, and password reset. `ApplicationController` includes `Clearance::Controller` and enforces `before_action :require_login` globally. Public actions (books index/show) use `skip_before_action :require_login`.

`SessionsController < Clearance::SessionsController` overrides `url_after_create` to redirect admins to `/admin` and everyone else to `/`.

## Authorization

Pundit policies live in `app/policies/`. Role checks use `admin?`, `moderator?`, and `moderator_or_above?` on `User`, which query the roles association:

- `BookPolicy` — index/show public; create for any signed-in user; update/destroy for moderator+
- `ReadingPolicy` — create/show for any signed-in user; update for owner or moderator+; destroy (soft delete) for moderator+ only; edit blocked on already-deleted records

`ReadingPolicy::Scope` returns all readings for moderator+, own readings only for members.

`Pundit::NotAuthorizedError` is rescued in `ApplicationController` and surfaces as a flash alert.

## Admin

`Admin::BaseController` enforces `require_moderator_or_above` for all routes under `/admin`. Individual controllers add `require_admin` where full admin access is needed.

| Route | Access |
|-------|--------|
| `/admin` — dashboard with site stats and most-read books | Admin only |
| `/admin/users` — user list with role assignment | Admin only |
| `/admin/readings` — reviewed readings with edit/delete actions | Moderator+ |

## Open Library integration

The book search at `/book_search` queries the Open Library API via `OpenLibraryService` and returns matching titles, authors, and cover images. Results populate the new-book form without a page reload (Stimulus + Turbo Frame).
