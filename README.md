# MoGroups

This gem provides functionality to allow a user to join multiple spaces (a generic name to represent a Company, Orgnisation, Account etc). It provides a generator to generate all the necessary models, controller, views and tests into your own project. This is preferential, as it is highly likely you will want to customize the logic and its easier and more transparent to do so with actual generated code rather than overriding methods. The downside is when updating this gem you will have to regenerate and use git to work out what code you want to merge in.

## Dependencies

This gem assumes Devise and Pundit are already installed in your app and you have a User model.

## What's generated

The generator provides the following models:

Space - represents a company, organisation etc
SpaceUser - a joins model that allows users to belong to many spaces and vice versa.
SpaceInvitation - a model to track an invitation to non users

In addition controllers, views and tests are generated.

Features:

- create a space for given user who will become the owner
- add other users
- change the role of a user
- change the owner of a group for another user
- tombstone a user (see below)
- ressurect a user (see below)
- invite non users to join the app and a particular space

## Tombstoning / Resurrecting

A user will at some point want to stop using your app. In this situation you need to decide what to do with their associated data.

a) leave their data in place for the benefit of other users
b) keep but redact their data "This comment is no longer available"
c) delete the data entirely.

This gem currently provides logic for a). You can customize for b) or c).

The gem will:

1. unassociate the user from the space_user record (user_id = nil)
2. copy across essential attributes over to the space_user from the user. Currently the `email` attribute but you can add customize to add others such as avatar, usename etc.
3. mark the space_user tombstoned.

With this, the user's data is visible to other users.

If the user joins the app again you can reassociate them with their space_user by using ressurecting them.

See `models/space.rb` for the methods.

The gem supports li

## Installation

Add this line to your application's Gemfile:

```ruby
bundle install mo_groups
```

And then execute:

```bash
$ rails g mo_groups:install
```

## Development / Testing

Important: To run tests use either `bin/test` or `rake test`. Do not use `rails test` because ...

All the models, controllers etc and majority of tests are written as generator templates as the end user will want to generte them into their own app.

This means if we actually want to run these tests we first have to run the generator into a dummy rails app `test/dummy` and then execute tests both in `./test` and `./test/dummy/test`

`test/helpers/suite_cleaner.rb` handles generating the code and also cleans up any generated files.
`bin/test` and `Rakefile` are setup to ensure both sets of tests are executed.

`rails test` by design only runs tests in `./test`.

## Contributing

Contribution directions go here.

## License

The gem is available as open source under the terms of the [MIT License](https://opensource.org/licenses/MIT).
