# HEADS UP: THIS IS WORK IN PROGRESS AND INCOMPLETE

Hi there. This project is incomplete. I'm sharing this code purely for others to learn from or to view my coding style. It is for my own personal usage and I do not intend to maintain it for others.
The guide and usage are written as how I want the gem to _eventually_ work and this may be outdated or change.

## A note about the code

I'm building this to:

- avoid repeatedly writing the non trivial boilerplate code to manage users and groups.
- experiment using some concepts from Domain Driven Design whilst still doing things the "Rails Way".

Since it's experimental, it's not how I usually write Rails apps (but its close).

Skip to the end (Architectural experiments with DDD etc) to learn more about what this entails, what I currently like about this approach, and what I don't.

# MoSpaces

Most of my projects require:

- an account (or company, organisation etc) to have multiple users.
- a subdomain for users to access their account on.

This gem provides this functionality. It allows a User to create a Space (a generic name to represent a Company, Organisation, Account etc) and invite others, assigning them different roles.

It also provides the logic for users to access their space via its subdomain.

Rather than hiding all this logic inside a gem, it provides a generator to generate all the necessary models, controller, views and tests into your own project.

I feel this is preferential, as it is highly likely you will want to customize the logic and it's easier and more transparent to do so with actual generated code rather than overriding methods whose source code is hidden away in a gem.

The downside is when updating this gem you will have to regenerate and use git to determine what code to merge.

## Preparation

This gem assumes Devise and Pundit are already installed in your app.

Ensure you:

- have set up a root_path in routes
- set up Devise and generated a User model
- set up Pundit and have an ApplicationPolicy

## Installation

Add this line to your application's Gemfile:

```ruby
gem 'mo_groups'
```

And then execute:

```bash
$ rails g mo_groups:install
```

### Update the generated initializer files

- edit generated routes in 'config/routes.rb' to suit your needs.
- edit `config/initializers/mo_groups.rb`
- edit `config/initializers/session_store.rb` to update the cookie key and your domain's tld_length.
  This is to allow Devise sessions to persist across subdomains e.g. session persists from logging in on www.yoursite.com to moving to the tenant.yoursite.com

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
- resurrect a user (see below)
- invite non users to join the app and a particular space

## Tombstoning / Resurrecting

A user will at some point want to stop using your app. In this situation you need to decide what to do with their associated data.

- a) leave their data in place for the benefit of other users
- b) keep but redact their data "This comment is no longer available"
- c) delete the data entirely.

This gem currently provides logic for a). You can customize for b) or c).

The gem will:

1. unassociate the user from the space_user record (user_id = nil)
2. copy essential attributes to the space_user from the user. Currently the `email` attribute but you can customize to add others such as avatar, username etc.
3. mark the space_user tombstoned.

With this, the user's data is visible to other users.

If the user joins the app again you can reassociate them with their space_user by using resurrecting them.

See `models/space.rb` for the methods.

## Development / Testing

## Contributing

As this is a personal gem and my time is limited, I can't promise to accept any PRs.

## Architectural experiments with DDD etc

The main concept I'm trying to use is the idea of grouping my models into related clusters (aka an aggregate in DDD) and having one model act as the sole public interface to that grouping. E.g. if this was billing, the aggregate would be the Plan, Subscription and Invoice model. The Plan would act as the interface to interacting with all these models and as much as possible interactions with the Subscription and Invoice would be limited to reading their attribute values.

So if we are creating a subscription for a plan for a user in a controller, we'd do something like

`Plan.create_subscription(user: current_user, plan_ref: :premium)`

rather than

`@plan.subscriptions.create(...)`

We'd also avoid updating subscriptions and invoices outside of the Plan e.g:

`@subscription.update(interval: :daily)`

This centralizes all your business logic (actions and querying) inside the aggregate rather than spread around your entire codebase. It also forces you to keep all DB interactions in this one place and thus makes controlling DB performance easier.

Downsides / Questions I've discovered so far:

- The aggregate should perform all fetching. This means fetching everything you need in a view up front. This is good as it forces you to consider N+1, but it also means you can't leverage russian doll caching.
- You still need to reference the child entities to create your views. So you have to be vigilant to try to avoid calling methods that hit the DB from outside the aggregate.
- Sometimes it reads more naturally when calling a method directly on the child entity than creating a method on the aggregate root.

## License

The gem is available as open source under the terms of the [MIT License](https://opensource.org/licenses/MIT).
