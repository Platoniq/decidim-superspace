# Decidim::Superspaces

[![[CI] Lint](https://github.com/Platoniq/decidim-superspace/actions/workflows/lint.yml/badge.svg)](https://github.com/Platoniq/decidim-superspace/actions/workflows/lint.yml)
[![[CI] Test](https://github.com/Platoniq/decidim-superspace/actions/workflows/test.yml/badge.svg)](https://github.com/Platoniq/decidim-superspace/actions/workflows/test.yml)
[![Maintainability](https://api.codeclimate.com/v1/badges/4d96d91a7d3b46294299/maintainability)](https://codeclimate.com/github/Platoniq/decidim-superspace/maintainability)
[![Coverage Status](https://coveralls.io/repos/github/Platoniq/decidim-superspace/badge.svg?branch=main)](https://coveralls.io/github/Platoniq/decidim-superspace?branch=main)

![superspace logos](https://github.com/user-attachments/assets/f4d82284-7a99-4b4b-b34d-ad92b427e036)

A participatory space to jointly manage assemblies and processes.

## Usage

Superspaces will be available as a Component for a Participatory
Space.

Each superspace can rename the sections of its public page (Assemblies,
Participatory Processes, Conferences) in its admin form, under "Section
titles", for example "Learning Spaces" instead of "Participatory Processes".
The titles are translatable; an empty title keeps the default one.

## Installation

Add this line to your application's Gemfile:

```ruby
gem "decidim-superspaces"
```

And then execute:

```bash
bundle
bin/rails decidim_superspaces:install:migrations
bin/rails db:migrate
```

## Contributing

Contributions are welcome !

We expect the contributions to follow the [Decidim's contribution guide](https://github.com/decidim/decidim/blob/develop/CONTRIBUTING.adoc).

## Security

Security is very important to us. If you have any issue regarding security, please disclose the information responsibly by sending an email to __francisco.bolivar [at] nazaries [dot] com__ and not by creating a Github issue.

## License

This engine is distributed under the GNU AFFERO GENERAL PUBLIC LICENSE.
