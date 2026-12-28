# Automations

Automations act on [Orders](https://developers.booqable.com/v4.html#orders) by themselves: when an order matches an automation's
conditions, Booqable sends an email, requests a payment, tags the order or its customer, or
creates a document for it.

An automation holds one or more condition groups, each with one or more conditions, and one or
more actions. Condition groups, conditions and actions have no endpoints of their own: write them
through the automation's `automation_condition_groups_attributes` and `automation_actions_attributes`,
and read them back as includes. Every automation needs at least one condition and one action.

## When an automation runs

An automation runs at most once for each order, whatever the outcome. What starts it depends on
its conditions:

- **Scheduled**: an automation with a relative date condition (`order_starts` or `order_stops`
  with a `relative_amount`) runs at that moment, such as one day before the rental starts.
  An order that only matches once its moment has passed, such as one reserved the day before a
  two-day reminder, gets no run.
- **On change**: any other automation runs when an order changes and then matches, such as when
  it is reserved. An order that already matched before the automation was switched on runs at
  its next change.

An automation with both kinds of condition, joined by `any`, runs on whichever comes first.

Every run checks the conditions again right before its actions, and is listed with what each
action did in [Automation runs](https://developers.booqable.com/v4.html#automation-runs). An automation is created switched off unless
`enabled` is `true`.

## Permissions and plans

Every automation endpoint needs an employee with the `settings` permission; anyone else gets a
`401`. Creating, changing, duplicating and installing need a plan with automations, and answer
`402` with code `feature_not_enabled` otherwise. Listing, fetching and deleting work on any plan.

Plans can limit how many automations are switched on at once. Switching one on past that limit
answers `403` with code `too_many_automations`. Automations that are switched off don't count.

## Conditions

The automation's `match` joins its condition groups: `all` (the default) needs every group to
match, `any` needs one. Each group's own `match` joins its conditions the same way.

A condition is written with a `type`, an `operator`, and the value attribute that type takes.
Included in a response, it has its own JSON:API type, such as `automation_order_status_conditions`
for `order_statuses`, while its `type` attribute keeps the written form.

Operator | Meaning
-- | --
`eq`, `not_eq` | Is, is not
`gt`, `lt` | Greater than, less than
`before`, `after` | Before or after a date; for a relative date, an amount of time before or after the rental starts or stops
`between` | Between `value_datetime` and `value_datetime_to`
`includes_any`, `includes_all`, `includes_none` | Is any of, is all of, is none of the `value_strings`
`present`, `blank` | Yes or no; for a list, has any value or is empty

Value attributes:

- `value_string`: one of the values listed for the type.
- `value_integer`: a whole number, 0 or more for counts and percentages. Amounts are in cents of the
  company's currency, weights in grams.
- `value_strings`: an array of tags, values or IDs. Leave it out under `present` and `blank`. Tags
  must already be on one of the company's orders (`order_tags`, which also accepts `webshop` and the
  store's pay later tag) or customers (`customer_tags`). IDs must be of records that aren't archived.
- Yes-or-no types take no value: the operator is the answer.
- Date types take a relative or an absolute value, never both. See [Dates](https://developers.booqable.com/v4.html#automations-conditions-dates).

Conditions about the customer never match an order without a customer, except `customer_presences`.

### Order

Type | Matches | Operators | Value
-- | -- | -- | --
`order_statuses` | The order's `status` | `eq`, `not_eq` | `value_string`: `draft`, `reserved`, `started`, `stopped`, `archived`, `canceled`
`order_item_statuses` | The order's `statuses`, every status its items are in | `includes_any`, `includes_all`, `includes_none` | `value_strings`: `reserved`, `started`, `stopped`
`order_starts` | The order's `starts_at` | See [Dates](https://developers.booqable.com/v4.html#automations-conditions-dates) |
`order_stops` | The order's `stops_at` | See [Dates](https://developers.booqable.com/v4.html#automations-conditions-dates) |
`order_tags` | The order's tags | `includes_any`, `includes_all`, `includes_none`, `present`, `blank` | `value_strings`: tags
`order_start_locations` | The order's `start_location_id` | `includes_any`, `includes_none` | `value_strings`: [Location](https://developers.booqable.com/v4.html#locations) IDs
`order_stop_locations` | The order's `stop_location_id` | `includes_any`, `includes_none` | `value_strings`: [Location](https://developers.booqable.com/v4.html#locations) IDs
`order_fulfillment_types` | The order's `fulfillment_type` | `eq`, `not_eq` | `value_string`: `pickup`, `delivery`
`order_products` | The products and bundles on the order; a variation counts as its product group | `includes_any`, `includes_all`, `includes_none` | `value_strings`: [ProductGroup](https://developers.booqable.com/v4.html#product-groups) and [Bundle](https://developers.booqable.com/v4.html#bundles) IDs
`order_collections` | The collections holding the order's products; a collection also holds its sub-collections' products | `includes_any`, `includes_all`, `includes_none` | `value_strings`: [Collection](https://developers.booqable.com/v4.html#collections) IDs, not `system` ones
`order_item_counts` | The order's `item_count` | `eq`, `not_eq`, `gt`, `lt` | `value_integer`
`order_weights` | The total weight of the order's lines | `gt`, `lt` | `value_integer`: grams
`order_shortages` | Whether the order has a shortage (`location_shortage`) | `present`, `blank` |

### Payments

Amounts are in cents and can be below zero, for example when an order is overpaid.

Type | Matches | Operators | Value
-- | -- | -- | --
`order_payment_statuses` | The order's `payment_status` | `eq`, `not_eq` | `value_string`: `paid`, `partially_paid`, `overpaid`, `payment_due`, `process_deposit`
`order_totals` | The order's `grand_total_with_tax_in_cents` | `gt`, `lt`, `eq`, `not_eq` | `value_integer`
`order_balance_dues` | The order's `total_to_be_paid_in_cents`, security deposit included | `gt`, `lt`, `eq`, `not_eq` | `value_integer`
`order_amount_dues` | The order's `amount_to_be_paid_in_cents`, security deposit left out | `gt`, `lt`, `eq`, `not_eq` | `value_integer`
`order_amount_paids` | The order's `amount_paid_in_cents` | `gt`, `lt`, `eq`, `not_eq` | `value_integer`
`order_amount_authorizeds` | What the order's succeeded [PaymentAuthorizations](https://developers.booqable.com/v4.html#payment-authorizations) can still capture of the order amount | `gt`, `lt`, `eq`, `not_eq` | `value_integer`
`order_deposits` | The order's `deposit_in_cents` | `gt`, `lt`, `eq`, `not_eq` | `value_integer`
`order_deposit_dues` | The order's `deposit_to_be_paid_in_cents` | `gt`, `lt`, `eq`, `not_eq` | `value_integer`
`order_deposit_paids` | The order's `deposit_paid_in_cents` | `gt`, `lt`, `eq`, `not_eq` | `value_integer`
`order_deposit_authorizeds` | What the order's succeeded [PaymentAuthorizations](https://developers.booqable.com/v4.html#payment-authorizations) can still capture of the security deposit | `gt`, `lt`, `eq`, `not_eq` | `value_integer`
`order_deposit_helds` | The order's `deposit_held_in_cents`, the security deposit kept at return | `gt`, `lt`, `eq`, `not_eq` | `value_integer`
`order_discounts` | The order's `discount_percentage` | `eq`, `not_eq`, `gt`, `lt` | `value_integer`: 0 to 100
`order_coupons` | The order's `coupon_id` | `includes_any`, `includes_none`, `present`, `blank` | `value_strings`: [Coupon](https://developers.booqable.com/v4.html#coupons) IDs

### Documents

Each asks whether the order has such a [Document](https://developers.booqable.com/v4.html#documents) that isn't archived.

Type | Matches | Operators | Value
-- | -- | -- | --
`order_contracts` | A contract | `present`, `blank` |
`order_signed_contracts` | A signed contract | `present`, `blank` |
`order_quotes` | A quote | `present`, `blank` |
`order_signed_quotes` | A signed quote | `present`, `blank` |
`order_pro_forma_invoices` | A pro forma invoice, so one that isn't finalized | `present`, `blank` |
`order_finalized_invoices` | A finalized invoice | `present`, `blank` |

### Customer

The customer's order count, revenue and balance due cover their reserved, started, stopped and
archived orders.

Type | Matches | Operators | Value
-- | -- | -- | --
`customer_presences` | Whether the order has a [Customer](https://developers.booqable.com/v4.html#customers) | `present`, `blank` |
`customer_tags` | The customer's tags | `includes_any`, `includes_all`, `includes_none`, `present`, `blank` | `value_strings`: tags
`customer_order_counts` | How many orders the customer has | `eq`, `not_eq`, `gt`, `lt` | `value_integer`
`customer_revenues` | The sum of the customer's orders, tax left out | `gt`, `lt`, `eq`, `not_eq` | `value_integer`: cents, 0 or more
`customer_balance_dues` | What the customer has left to pay across their orders | `gt`, `lt`, `eq`, `not_eq` | `value_integer`: cents
`customer_discounts` | The customer's `discount_percentage` | `eq`, `not_eq`, `gt`, `lt` | `value_integer`: 0 to 100
`customer_deposits` | The customer's `deposit_type` | `eq`, `not_eq` | `value_string`: `default`, `none`, `percentage_total`, `percentage`, `fixed`
`customer_legal_types` | The customer's `legal_type`; blank counts as `person` | `eq`, `not_eq` | `value_string`: `person`, `commercial`
`customer_marketing_consents` | The customer's `email_marketing_consented` | `present`, `blank` |

### Dates

`order_starts` and `order_stops` take one of two forms:

- **Relative**: `operator` `before` or `after`, with `relative_amount` (a whole number above 0)
  and `relative_unit` (`hours`, `days` or `weeks`). An automation with one is scheduled: with
  `before`, 1, `days` on `order_starts`, it runs one day before the rental starts.
- **Absolute**: `operator` `eq`, `not_eq`, `before` or `after` with `value_datetime`, or `between`
  with `value_datetime` and a later `value_datetime_to`. These are the date and time at the
  company's location, as the order's `starts_at` and `stops_at` are. See
  [Rental Period and Time Zones](https://developers.booqable.com/v4.html#orders-rental-period-and-time-zones).

Responses also include a read-only `value_mode`, `relative` or `absolute`, which follows from the
attributes above. Leave it out when writing: sending it is an error.

## Actions

Type | What it does | Attributes
-- | -- | --
`send_emails` | Emails the customer an [EmailTemplate](https://developers.booqable.com/v4.html#email-templates). An automation can send each template once | `email_template_id`
`payment_requests` | Requests a payment on the order: a percentage of the amount still to pay (`amount_to_be_paid_in_cents`) and of the security deposit still to pay (`deposit_to_be_paid_in_cents`) | `payment_type`: `charge` or `authorize`; `order_amount_percentage` and `security_deposit_percentage`: 0 to 100; `description` (optional)
`tag_orders` | Adds tags to the order | `tag_list`: tags, lowercased
`tag_customers` | Adds tags to the order's customer | `tag_list`: tags, lowercased
`finalize_invoices` | Finalizes the order's invoice |
`create_quotes` | Creates a quote for the order |
`create_contracts` | Creates a contract for the order |

Included in a response, an action has its own JSON:API type, such as `automation_send_email_actions`
for `send_emails`, while its `type` attribute keeps the written form.

Actions run in `position` order, which follows the order they were added in unless a `position`
is given. Emails always go out last, and carry what the other actions made: the payment request's
link, and the invoice, quote or contract. When one of those actions made nothing, the email isn't
sent.

## Changing conditions and actions

Updating an automation with `automation_condition_groups_attributes` or `automation_actions_attributes`:

- An entry with an `id` changes that group, condition or action; an entry without one adds it.
- `{ "id": "...", "_destroy": true }` removes it. Removing a group removes its conditions.
- Entries left out stay as they are.
- A condition's or action's `type` can't change: remove it and add another.
- A group can't lose its last condition, and an automation its last group or action.

Errors on a nested entry point to it, such as
`automation_condition_groups[0].automation_conditions[1].value_string`. A `type` that doesn't exist
answers `422` with `is not a valid type`.

## Relationships
Name | Description
-- | --
`automation_actions` | **[Automation actions](https://developers.booqable.com/v4.html#automation-actions)** `hasmany`<br>The actions this automation performs. Written through `automation_actions_attributes`. See [Actions](https://developers.booqable.com/v4.html#automations-actions). 
`automation_condition_groups` | **[Automation condition groups](https://developers.booqable.com/v4.html#automation-condition-groups)** `hasmany`<br>The condition groups of this automation, each with its conditions: include `automation_condition_groups.automation_conditions`. Written through `automation_condition_groups_attributes`. See [Conditions](https://developers.booqable.com/v4.html#automations-conditions). 


Check matching attributes under [Fields](https://developers.booqable.com/v4.html#automations-fields) to see which relations can be written.
<br/ >
Check each individual operation to see which relations can be included as a sideload.
## Fields

 Name | Description
-- | --
`automation_actions_attributes` | **array** `writeonly`<br>The actions to add, change or remove. See [Actions](https://developers.booqable.com/v4.html#automations-actions). 
`automation_condition_groups_attributes` | **array** `writeonly`<br>The condition groups to add, change or remove. Each has a `match` (`all` or `any`) and `automation_conditions_attributes`, the conditions to add, change or remove. See [Conditions](https://developers.booqable.com/v4.html#automations-conditions). 
`created_at` | **datetime** `readonly`<br>When the resource was created.
`description` | **string** `nullable`<br>What the automation is for. 
`enabled` | **boolean** <br>Whether the automation runs. An automation is created switched off unless this is `true`. Switching it on can be refused when the plan's limit of active automations is reached. 
`id` | **uuid** `readonly`<br>Primary key.
`match` | **string** <br>How the condition groups combine: `all` needs every group to match, `any` needs one. Defaults to `all`.<br> One of: `all`, `any`.
`name` | **string** <br>Name of the automation, unique within the company regardless of case. At most 80 characters. 
`updated_at` | **datetime** `readonly`<br>When the resource was last updated.


## List automations

`filter[q]` matches part of the name or the description, ignoring case. The whole value is
searched for, commas included.

> How to fetch a list of automations:

```shell
  curl --get 'https://example.booqable.com/api/4/automations'
       --header 'content-type: application/json'
```

> A 200 status response looks like this:

```json
  {
    "data": [
      {
        "id": "e48e654e-9d76-4112-84f8-4ba3be0861a2",
        "type": "automations",
        "attributes": {
          "created_at": "2028-04-11T09:38:01.000000+00:00",
          "updated_at": "2028-04-11T09:38:01.000000+00:00",
          "name": "Pickup reminder",
          "description": "Emails the customer the day before pickup",
          "enabled": false,
          "match": "all"
        },
        "relationships": {}
      }
    ],
    "meta": {}
  }
```

> How to search automations by name or description:

```shell
  curl --get 'https://example.booqable.com/api/4/automations'
       --header 'content-type: application/json'
       --data-urlencode 'filter[q]=pickup'
```

> A 200 status response looks like this:

```json
  {
    "data": [
      {
        "id": "2466b344-bf83-4e2c-836c-9faf87e2ceaf",
        "type": "automations",
        "attributes": {
          "created_at": "2022-09-03T06:23:01.000000+00:00",
          "updated_at": "2022-09-03T06:23:01.000000+00:00",
          "name": "Pickup reminder",
          "description": "Emails the customer the day before pickup",
          "enabled": false,
          "match": "all"
        },
        "relationships": {}
      }
    ],
    "meta": {}
  }
```

### HTTP Request

`GET /api/4/automations`

### Request params

This request accepts the following parameters:

Name | Description
-- | --
`fields[]` | **array** <br>List of comma separated fields to include instead of the default fields. `?fields[automations]=created_at,updated_at,name`
`filter` | **hash** <br>The filters to apply `?filter[attribute][eq]=value`
`meta` | **hash** <br>Metadata to send along. `?meta[total][]=count`
`page[number]` | **string** <br>The page to request.
`page[size]` | **string** <br>The amount of items per page.
`sort` | **string** <br>How to sort the data. `?sort=attribute1,-attribute2`


### Filters

This request can be filtered on:

Name | Description
-- | --
`created_at` | **datetime** <br>`eq`, `not_eq`, `gt`, `gte`, `lt`, `lte`
`description` | **string** <br>`eq`, `not_eq`, `eql`, `not_eql`, `prefix`, `not_prefix`, `suffix`, `not_suffix`, `match`, `not_match`
`enabled` | **boolean** <br>`eq`
`id` | **uuid** <br>`eq`, `not_eq`
`match` | **string** <br>`eq`, `not_eq`, `eql`, `not_eql`, `prefix`, `not_prefix`, `suffix`, `not_suffix`, `match`, `not_match`
`name` | **string** <br>`eq`, `not_eq`, `eql`, `not_eql`, `prefix`, `not_prefix`, `suffix`, `not_suffix`, `match`, `not_match`
`q` | **string** <br>`eq`
`updated_at` | **datetime** <br>`eq`, `not_eq`, `gt`, `gte`, `lt`, `lte`


### Meta

Results can be aggregated on:

Name | Description
-- | --
`total` | **array** <br>`count`


### Includes

This request does not accept any includes
## Fetch an automation


> How to fetch an automation with its conditions and actions:

```shell
  curl --get 'https://example.booqable.com/api/4/automations/d67ed000-0df4-41c0-882a-d49373517a85'
       --header 'content-type: application/json'
       --data-urlencode 'include=automation_condition_groups.automation_conditions,automation_actions'
```

> A 200 status response looks like this:

```json
  {
    "data": {
      "id": "d67ed000-0df4-41c0-882a-d49373517a85",
      "type": "automations",
      "attributes": {
        "created_at": "2021-02-18T02:13:00.000000+00:00",
        "updated_at": "2021-02-18T02:13:00.000000+00:00",
        "name": "Pickup reminder",
        "description": "Emails the customer the day before pickup",
        "enabled": true,
        "match": "all"
      },
      "relationships": {
        "automation_actions": {
          "data": [
            {
              "type": "automation_send_email_actions",
              "id": "5169c69d-8951-44b5-8e8b-c25aa0690a94"
            }
          ]
        },
        "automation_condition_groups": {
          "data": [
            {
              "type": "automation_condition_groups",
              "id": "26e1702a-26a7-4eb1-8ea5-5008254d4f45"
            }
          ]
        }
      }
    },
    "included": [
      {
        "id": "5169c69d-8951-44b5-8e8b-c25aa0690a94",
        "type": "automation_send_email_actions",
        "attributes": {
          "created_at": "2021-02-18T02:13:00.000000+00:00",
          "updated_at": "2021-02-18T02:13:00.000000+00:00",
          "type": "send_emails",
          "position": 1,
          "automation_id": "d67ed000-0df4-41c0-882a-d49373517a85",
          "email_template_id": "e19bc9a7-8b52-4c7c-8859-2b6cf5223141"
        },
        "relationships": {}
      },
      {
        "id": "26e1702a-26a7-4eb1-8ea5-5008254d4f45",
        "type": "automation_condition_groups",
        "attributes": {
          "created_at": "2021-02-18T02:13:00.000000+00:00",
          "updated_at": "2021-02-18T02:13:00.000000+00:00",
          "match": "all",
          "automation_id": "d67ed000-0df4-41c0-882a-d49373517a85"
        },
        "relationships": {
          "automation_conditions": {
            "data": [
              {
                "type": "automation_order_status_conditions",
                "id": "e0e6fe30-36c3-46ad-8263-9edb7416473c"
              },
              {
                "type": "automation_order_start_conditions",
                "id": "98cefa0d-b4f8-450f-85d1-2414f8aec336"
              }
            ]
          }
        }
      },
      {
        "id": "e0e6fe30-36c3-46ad-8263-9edb7416473c",
        "type": "automation_order_status_conditions",
        "attributes": {
          "created_at": "2021-02-18T02:13:00.000000+00:00",
          "updated_at": "2021-02-18T02:13:00.000000+00:00",
          "type": "order_statuses",
          "operator": "eq",
          "automation_condition_group_id": "26e1702a-26a7-4eb1-8ea5-5008254d4f45",
          "value_string": "reserved"
        },
        "relationships": {}
      },
      {
        "id": "98cefa0d-b4f8-450f-85d1-2414f8aec336",
        "type": "automation_order_start_conditions",
        "attributes": {
          "created_at": "2021-02-18T02:13:00.000000+00:00",
          "updated_at": "2021-02-18T02:13:00.000000+00:00",
          "type": "order_starts",
          "operator": "before",
          "automation_condition_group_id": "26e1702a-26a7-4eb1-8ea5-5008254d4f45",
          "value_datetime": null,
          "value_datetime_to": null,
          "relative_amount": 1,
          "relative_unit": "days",
          "value_mode": "relative"
        },
        "relationships": {}
      }
    ],
    "meta": {}
  }
```

### HTTP Request

`GET /api/4/automations/{id}`

### Request params

This request accepts the following parameters:

Name | Description
-- | --
`fields[]` | **array** <br>List of comma separated fields to include instead of the default fields. `?fields[automations]=created_at,updated_at,name`
`include` | **string** <br>List of comma seperated relationships to sideload. `?include=automation_actions,automation_condition_groups`


### Includes

This request accepts the following includes:

<ul>
  <li><code>automation_actions</code></li>
  <li>
    <code>automation_condition_groups</code>
    <ul>
      <li><code>automation_conditions</code></li>
    </ul>
  </li>
</ul>


## Create an automation


> How to create an automation that emails a reminder the day before pickup:

```shell
  curl --request POST
       --url 'https://example.booqable.com/api/4/automations'
       --header 'content-type: application/json'
       --data '{
         "data": {
           "type": "automations",
           "attributes": {
             "name": "Pickup reminder",
             "description": "Emails the customer the day before pickup",
             "enabled": true,
             "automation_condition_groups_attributes": [
               {
                 "match": "all",
                 "automation_conditions_attributes": [
                   {
                     "type": "order_statuses",
                     "operator": "eq",
                     "value_string": "reserved"
                   },
                   {
                     "type": "order_starts",
                     "operator": "before",
                     "relative_amount": 1,
                     "relative_unit": "days"
                   }
                 ]
               }
             ],
             "automation_actions_attributes": [
               {
                 "type": "send_emails",
                 "email_template_id": "49234be9-8899-4883-8c8e-58430de76d3b"
               }
             ]
           }
         },
         "include": "automation_condition_groups.automation_conditions,automation_actions"
       }'
```

> A 201 status response looks like this:

```json
  {
    "data": {
      "id": "e2b0bb3b-95b1-4cbb-858d-3fa3c2421c41",
      "type": "automations",
      "attributes": {
        "created_at": "2023-04-10T23:27:00.000000+00:00",
        "updated_at": "2023-04-10T23:27:00.000000+00:00",
        "name": "Pickup reminder",
        "description": "Emails the customer the day before pickup",
        "enabled": true,
        "match": "all"
      },
      "relationships": {
        "automation_actions": {
          "data": [
            {
              "type": "automation_send_email_actions",
              "id": "46257ac3-ed7f-418c-8b8f-3b3af080aa7c"
            }
          ]
        },
        "automation_condition_groups": {
          "data": [
            {
              "type": "automation_condition_groups",
              "id": "624e1ade-9159-46f5-898f-13f0c9664c8f"
            }
          ]
        }
      }
    },
    "included": [
      {
        "id": "46257ac3-ed7f-418c-8b8f-3b3af080aa7c",
        "type": "automation_send_email_actions",
        "attributes": {
          "created_at": "2023-04-10T23:27:00.000000+00:00",
          "updated_at": "2023-04-10T23:27:00.000000+00:00",
          "type": "send_emails",
          "position": 1,
          "automation_id": "e2b0bb3b-95b1-4cbb-858d-3fa3c2421c41",
          "email_template_id": "49234be9-8899-4883-8c8e-58430de76d3b"
        },
        "relationships": {}
      },
      {
        "id": "624e1ade-9159-46f5-898f-13f0c9664c8f",
        "type": "automation_condition_groups",
        "attributes": {
          "created_at": "2023-04-10T23:27:00.000000+00:00",
          "updated_at": "2023-04-10T23:27:00.000000+00:00",
          "match": "all",
          "automation_id": "e2b0bb3b-95b1-4cbb-858d-3fa3c2421c41"
        },
        "relationships": {
          "automation_conditions": {
            "data": [
              {
                "type": "automation_order_status_conditions",
                "id": "9396f213-5f0b-4a25-8f09-5012e9e52090"
              },
              {
                "type": "automation_order_start_conditions",
                "id": "97512024-fe5b-4040-8ab5-4ce11f130630"
              }
            ]
          }
        }
      },
      {
        "id": "9396f213-5f0b-4a25-8f09-5012e9e52090",
        "type": "automation_order_status_conditions",
        "attributes": {
          "created_at": "2023-04-10T23:27:00.000000+00:00",
          "updated_at": "2023-04-10T23:27:00.000000+00:00",
          "type": "order_statuses",
          "operator": "eq",
          "automation_condition_group_id": "624e1ade-9159-46f5-898f-13f0c9664c8f",
          "value_string": "reserved"
        },
        "relationships": {}
      },
      {
        "id": "97512024-fe5b-4040-8ab5-4ce11f130630",
        "type": "automation_order_start_conditions",
        "attributes": {
          "created_at": "2023-04-10T23:27:00.000000+00:00",
          "updated_at": "2023-04-10T23:27:00.000000+00:00",
          "type": "order_starts",
          "operator": "before",
          "automation_condition_group_id": "624e1ade-9159-46f5-898f-13f0c9664c8f",
          "value_datetime": null,
          "value_datetime_to": null,
          "relative_amount": 1,
          "relative_unit": "days",
          "value_mode": "relative"
        },
        "relationships": {}
      }
    ],
    "meta": {}
  }
```

> How to create an automation that requests payment when an order is reserved:

```shell
  curl --request POST
       --url 'https://example.booqable.com/api/4/automations'
       --header 'content-type: application/json'
       --data '{
         "data": {
           "type": "automations",
           "attributes": {
             "name": "Request payment when reserved",
             "automation_condition_groups_attributes": [
               {
                 "match": "all",
                 "automation_conditions_attributes": [
                   {
                     "type": "order_statuses",
                     "operator": "eq",
                     "value_string": "reserved"
                   },
                   {
                     "type": "order_amount_dues",
                     "operator": "gt",
                     "value_integer": 0
                   },
                   {
                     "type": "order_tags",
                     "operator": "includes_none",
                     "value_strings": [
                       "invoiced"
                     ]
                   }
                 ]
               }
             ],
             "automation_actions_attributes": [
               {
                 "type": "payment_requests",
                 "payment_type": "charge",
                 "order_amount_percentage": 100,
                 "security_deposit_percentage": 0,
                 "description": "Payment for your rental"
               },
               {
                 "type": "tag_orders",
                 "tag_list": [
                   "payment-requested"
                 ]
               }
             ]
           }
         },
         "include": "automation_condition_groups.automation_conditions,automation_actions"
       }'
```

> A 201 status response looks like this:

```json
  {
    "data": {
      "id": "d6a91c3c-36d1-4e18-87e2-7b20e8cfaa1e",
      "type": "automations",
      "attributes": {
        "created_at": "2021-08-27T00:59:11.000000+00:00",
        "updated_at": "2021-08-27T00:59:11.000000+00:00",
        "name": "Request payment when reserved",
        "description": null,
        "enabled": false,
        "match": "all"
      },
      "relationships": {
        "automation_actions": {
          "data": [
            {
              "type": "automation_payment_request_actions",
              "id": "8eb27ef3-2545-4207-83a4-b8192dfea7ed"
            },
            {
              "type": "automation_tag_order_actions",
              "id": "607b449a-6114-4fd4-85a8-c29e018cff08"
            }
          ]
        },
        "automation_condition_groups": {
          "data": [
            {
              "type": "automation_condition_groups",
              "id": "2dc0c170-cae3-4752-8a1e-d863f3df9a79"
            }
          ]
        }
      }
    },
    "included": [
      {
        "id": "8eb27ef3-2545-4207-83a4-b8192dfea7ed",
        "type": "automation_payment_request_actions",
        "attributes": {
          "created_at": "2021-08-27T00:59:11.000000+00:00",
          "updated_at": "2021-08-27T00:59:11.000000+00:00",
          "type": "payment_requests",
          "position": 1,
          "automation_id": "d6a91c3c-36d1-4e18-87e2-7b20e8cfaa1e",
          "payment_type": "charge",
          "order_amount_percentage": 100,
          "security_deposit_percentage": 0,
          "description": "Payment for your rental"
        },
        "relationships": {}
      },
      {
        "id": "607b449a-6114-4fd4-85a8-c29e018cff08",
        "type": "automation_tag_order_actions",
        "attributes": {
          "created_at": "2021-08-27T00:59:11.000000+00:00",
          "updated_at": "2021-08-27T00:59:11.000000+00:00",
          "type": "tag_orders",
          "position": 2,
          "automation_id": "d6a91c3c-36d1-4e18-87e2-7b20e8cfaa1e",
          "tag_list": [
            "payment-requested"
          ]
        },
        "relationships": {}
      },
      {
        "id": "2dc0c170-cae3-4752-8a1e-d863f3df9a79",
        "type": "automation_condition_groups",
        "attributes": {
          "created_at": "2021-08-27T00:59:11.000000+00:00",
          "updated_at": "2021-08-27T00:59:11.000000+00:00",
          "match": "all",
          "automation_id": "d6a91c3c-36d1-4e18-87e2-7b20e8cfaa1e"
        },
        "relationships": {
          "automation_conditions": {
            "data": [
              {
                "type": "automation_order_status_conditions",
                "id": "ea719e4c-87bf-4bba-8d12-e22c05b143a9"
              },
              {
                "type": "automation_order_amount_due_conditions",
                "id": "0e9cffe6-14ab-4a25-8e7f-8efe865e6fc1"
              },
              {
                "type": "automation_order_tag_conditions",
                "id": "b8791fa2-2c88-4783-8958-712b90e5bd49"
              }
            ]
          }
        }
      },
      {
        "id": "ea719e4c-87bf-4bba-8d12-e22c05b143a9",
        "type": "automation_order_status_conditions",
        "attributes": {
          "created_at": "2021-08-27T00:59:11.000000+00:00",
          "updated_at": "2021-08-27T00:59:11.000000+00:00",
          "type": "order_statuses",
          "operator": "eq",
          "automation_condition_group_id": "2dc0c170-cae3-4752-8a1e-d863f3df9a79",
          "value_string": "reserved"
        },
        "relationships": {}
      },
      {
        "id": "0e9cffe6-14ab-4a25-8e7f-8efe865e6fc1",
        "type": "automation_order_amount_due_conditions",
        "attributes": {
          "created_at": "2021-08-27T00:59:11.000000+00:00",
          "updated_at": "2021-08-27T00:59:11.000000+00:00",
          "type": "order_amount_dues",
          "operator": "gt",
          "automation_condition_group_id": "2dc0c170-cae3-4752-8a1e-d863f3df9a79",
          "value_integer": 0
        },
        "relationships": {}
      },
      {
        "id": "b8791fa2-2c88-4783-8958-712b90e5bd49",
        "type": "automation_order_tag_conditions",
        "attributes": {
          "created_at": "2021-08-27T00:59:11.000000+00:00",
          "updated_at": "2021-08-27T00:59:11.000000+00:00",
          "type": "order_tags",
          "operator": "includes_none",
          "automation_condition_group_id": "2dc0c170-cae3-4752-8a1e-d863f3df9a79",
          "value_strings": [
            "invoiced"
          ]
        },
        "relationships": {}
      }
    ],
    "meta": {}
  }
```

> How to create an automation whose condition groups are joined by OR:

```shell
  curl --request POST
       --url 'https://example.booqable.com/api/4/automations'
       --header 'content-type: application/json'
       --data '{
         "data": {
           "type": "automations",
           "attributes": {
             "name": "Thank you",
             "match": "any",
             "automation_condition_groups_attributes": [
               {
                 "match": "all",
                 "automation_conditions_attributes": [
                   {
                     "type": "order_statuses",
                     "operator": "eq",
                     "value_string": "stopped"
                   }
                 ]
               },
               {
                 "match": "all",
                 "automation_conditions_attributes": [
                   {
                     "type": "order_statuses",
                     "operator": "eq",
                     "value_string": "archived"
                   }
                 ]
               }
             ],
             "automation_actions_attributes": [
               {
                 "type": "send_emails",
                 "email_template_id": "91ebaed7-f08b-4c5b-874a-f0290839a307"
               }
             ]
           }
         },
         "include": "automation_condition_groups.automation_conditions"
       }'
```

> A 201 status response looks like this:

```json
  {
    "data": {
      "id": "dd6a47e7-4616-4f62-8c81-65de90fa6cb7",
      "type": "automations",
      "attributes": {
        "created_at": "2016-12-11T16:57:09.000000+00:00",
        "updated_at": "2016-12-11T16:57:09.000000+00:00",
        "name": "Thank you",
        "description": null,
        "enabled": false,
        "match": "any"
      },
      "relationships": {
        "automation_condition_groups": {
          "data": [
            {
              "type": "automation_condition_groups",
              "id": "e4df9e68-6283-4849-8ab6-b39cb1fc486b"
            },
            {
              "type": "automation_condition_groups",
              "id": "cf771ed5-bec3-4e8c-8647-9e74c517139b"
            }
          ]
        }
      }
    },
    "included": [
      {
        "id": "e4df9e68-6283-4849-8ab6-b39cb1fc486b",
        "type": "automation_condition_groups",
        "attributes": {
          "created_at": "2016-12-11T16:57:09.000000+00:00",
          "updated_at": "2016-12-11T16:57:09.000000+00:00",
          "match": "all",
          "automation_id": "dd6a47e7-4616-4f62-8c81-65de90fa6cb7"
        },
        "relationships": {
          "automation_conditions": {
            "data": [
              {
                "type": "automation_order_status_conditions",
                "id": "4dafb5c5-10ad-4453-8110-d77be353b2bd"
              }
            ]
          }
        }
      },
      {
        "id": "cf771ed5-bec3-4e8c-8647-9e74c517139b",
        "type": "automation_condition_groups",
        "attributes": {
          "created_at": "2016-12-11T16:57:09.000000+00:00",
          "updated_at": "2016-12-11T16:57:09.000000+00:00",
          "match": "all",
          "automation_id": "dd6a47e7-4616-4f62-8c81-65de90fa6cb7"
        },
        "relationships": {
          "automation_conditions": {
            "data": [
              {
                "type": "automation_order_status_conditions",
                "id": "147c1501-0c72-4f78-8c90-5db50baaa3ef"
              }
            ]
          }
        }
      },
      {
        "id": "4dafb5c5-10ad-4453-8110-d77be353b2bd",
        "type": "automation_order_status_conditions",
        "attributes": {
          "created_at": "2016-12-11T16:57:09.000000+00:00",
          "updated_at": "2016-12-11T16:57:09.000000+00:00",
          "type": "order_statuses",
          "operator": "eq",
          "automation_condition_group_id": "e4df9e68-6283-4849-8ab6-b39cb1fc486b",
          "value_string": "stopped"
        },
        "relationships": {}
      },
      {
        "id": "147c1501-0c72-4f78-8c90-5db50baaa3ef",
        "type": "automation_order_status_conditions",
        "attributes": {
          "created_at": "2016-12-11T16:57:09.000000+00:00",
          "updated_at": "2016-12-11T16:57:09.000000+00:00",
          "type": "order_statuses",
          "operator": "eq",
          "automation_condition_group_id": "cf771ed5-bec3-4e8c-8647-9e74c517139b",
          "value_string": "archived"
        },
        "relationships": {}
      }
    ],
    "meta": {}
  }
```

### HTTP Request

`POST /api/4/automations`

### Request params

This request accepts the following parameters:

Name | Description
-- | --
`fields[]` | **array** <br>List of comma separated fields to include instead of the default fields. `?fields[automations]=created_at,updated_at,name`
`include` | **string** <br>List of comma seperated relationships to sideload. `?include=automation_actions,automation_condition_groups`


### Request body

This request accepts the following body:

Name | Description
-- | --
`data[attributes][automation_actions_attributes][]` | **array** <br>The actions to add, change or remove. See [Actions](https://developers.booqable.com/v4.html#automations-actions). 
`data[attributes][automation_condition_groups_attributes][]` | **array** <br>The condition groups to add, change or remove. Each has a `match` (`all` or `any`) and `automation_conditions_attributes`, the conditions to add, change or remove. See [Conditions](https://developers.booqable.com/v4.html#automations-conditions). 
`data[attributes][description]` | **string** <br>What the automation is for. 
`data[attributes][enabled]` | **boolean** <br>Whether the automation runs. An automation is created switched off unless this is `true`. Switching it on can be refused when the plan's limit of active automations is reached. 
`data[attributes][match]` | **string** <br>How the condition groups combine: `all` needs every group to match, `any` needs one. Defaults to `all`.<br> One of: `all`, `any`.
`data[attributes][name]` | **string** <br>Name of the automation, unique within the company regardless of case. At most 80 characters. 


### Includes

This request accepts the following includes:

<ul>
  <li><code>automation_actions</code></li>
  <li>
    <code>automation_condition_groups</code>
    <ul>
      <li><code>automation_conditions</code></li>
    </ul>
  </li>
</ul>


## Update an automation


> How to switch an automation on:

```shell
  curl --request PUT
       --url 'https://example.booqable.com/api/4/automations/7d91b1ae-2e23-44ad-8f00-c5e388ad85bf'
       --header 'content-type: application/json'
       --data '{
         "data": {
           "id": "7d91b1ae-2e23-44ad-8f00-c5e388ad85bf",
           "type": "automations",
           "attributes": {
             "enabled": true
           }
         }
       }'
```

> A 200 status response looks like this:

```json
  {
    "data": {
      "id": "7d91b1ae-2e23-44ad-8f00-c5e388ad85bf",
      "type": "automations",
      "attributes": {
        "created_at": "2026-04-27T22:30:12.000000+00:00",
        "updated_at": "2026-04-27T22:30:12.000000+00:00",
        "name": "Pickup reminder",
        "description": null,
        "enabled": true,
        "match": "all"
      },
      "relationships": {}
    },
    "meta": {}
  }
```

> How to change, add and remove conditions:

```shell
  curl --request PUT
       --url 'https://example.booqable.com/api/4/automations/ba354550-1115-467c-8ce0-aee22d8798f5'
       --header 'content-type: application/json'
       --data '{
         "data": {
           "id": "ba354550-1115-467c-8ce0-aee22d8798f5",
           "type": "automations",
           "attributes": {
             "automation_condition_groups_attributes": [
               {
                 "id": "9e142051-3878-4060-8004-21a03b62fc79",
                 "automation_conditions_attributes": [
                   {
                     "id": "1c109e2d-2d1d-4da7-88f5-d9a9afd900f2",
                     "relative_amount": 2
                   },
                   {
                     "id": "e2034ab9-f5b7-4920-8d0a-d31d06628fbf",
                     "_destroy": true
                   },
                   {
                     "type": "customer_presences",
                     "operator": "present"
                   }
                 ]
               }
             ]
           }
         },
         "include": "automation_condition_groups.automation_conditions"
       }'
```

> A 200 status response looks like this:

```json
  {
    "data": {
      "id": "ba354550-1115-467c-8ce0-aee22d8798f5",
      "type": "automations",
      "attributes": {
        "created_at": "2019-06-28T03:52:03.000000+00:00",
        "updated_at": "2019-06-28T03:52:03.000000+00:00",
        "name": "Pickup reminder",
        "description": null,
        "enabled": false,
        "match": "all"
      },
      "relationships": {
        "automation_condition_groups": {
          "data": [
            {
              "type": "automation_condition_groups",
              "id": "9e142051-3878-4060-8004-21a03b62fc79"
            }
          ]
        }
      }
    },
    "included": [
      {
        "id": "9e142051-3878-4060-8004-21a03b62fc79",
        "type": "automation_condition_groups",
        "attributes": {
          "created_at": "2019-06-28T03:52:03.000000+00:00",
          "updated_at": "2019-06-28T03:52:03.000000+00:00",
          "match": "all",
          "automation_id": "ba354550-1115-467c-8ce0-aee22d8798f5"
        },
        "relationships": {
          "automation_conditions": {
            "data": [
              {
                "type": "automation_order_status_conditions",
                "id": "970b2f87-6054-46a0-8da6-ca16ca2e45d4"
              },
              {
                "type": "automation_order_start_conditions",
                "id": "1c109e2d-2d1d-4da7-88f5-d9a9afd900f2"
              },
              {
                "type": "automation_customer_presence_conditions",
                "id": "b98e3a26-4460-4a91-8858-40ba38d4aaf5"
              }
            ]
          }
        }
      },
      {
        "id": "970b2f87-6054-46a0-8da6-ca16ca2e45d4",
        "type": "automation_order_status_conditions",
        "attributes": {
          "created_at": "2019-06-28T03:52:03.000000+00:00",
          "updated_at": "2019-06-28T03:52:03.000000+00:00",
          "type": "order_statuses",
          "operator": "eq",
          "automation_condition_group_id": "9e142051-3878-4060-8004-21a03b62fc79",
          "value_string": "reserved"
        },
        "relationships": {}
      },
      {
        "id": "1c109e2d-2d1d-4da7-88f5-d9a9afd900f2",
        "type": "automation_order_start_conditions",
        "attributes": {
          "created_at": "2019-06-28T03:52:03.000000+00:00",
          "updated_at": "2019-06-28T03:52:03.000000+00:00",
          "type": "order_starts",
          "operator": "before",
          "automation_condition_group_id": "9e142051-3878-4060-8004-21a03b62fc79",
          "value_datetime": null,
          "value_datetime_to": null,
          "relative_amount": 2,
          "relative_unit": "days",
          "value_mode": "relative"
        },
        "relationships": {}
      },
      {
        "id": "b98e3a26-4460-4a91-8858-40ba38d4aaf5",
        "type": "automation_customer_presence_conditions",
        "attributes": {
          "created_at": "2019-06-28T03:52:03.000000+00:00",
          "updated_at": "2019-06-28T03:52:03.000000+00:00",
          "type": "customer_presences",
          "operator": "present",
          "automation_condition_group_id": "9e142051-3878-4060-8004-21a03b62fc79"
        },
        "relationships": {}
      }
    ],
    "meta": {}
  }
```

> Switch an automation on past the plan's limit:

```shell
  curl --request PUT
       --url 'https://example.booqable.com/api/4/automations/877a62d2-ecf3-4cb8-80a8-ebce40c85e38'
       --header 'content-type: application/json'
       --data '{
         "data": {
           "id": "877a62d2-ecf3-4cb8-80a8-ebce40c85e38",
           "type": "automations",
           "attributes": {
             "enabled": true
           }
         }
       }'
```

> A 403 status response looks like this:

```json
  {
    "errors": [
      {
        "code": "too_many_automations",
        "status": "403",
        "title": "Too many automations",
        "detail": "Your plan allows 1 active automation; upgrading allows more",
        "meta": null
      }
    ]
  }
```

### HTTP Request

`PUT /api/4/automations/{id}`

### Request params

This request accepts the following parameters:

Name | Description
-- | --
`fields[]` | **array** <br>List of comma separated fields to include instead of the default fields. `?fields[automations]=created_at,updated_at,name`
`include` | **string** <br>List of comma seperated relationships to sideload. `?include=automation_actions,automation_condition_groups`


### Request body

This request accepts the following body:

Name | Description
-- | --
`data[attributes][automation_actions_attributes][]` | **array** <br>The actions to add, change or remove. See [Actions](https://developers.booqable.com/v4.html#automations-actions). 
`data[attributes][automation_condition_groups_attributes][]` | **array** <br>The condition groups to add, change or remove. Each has a `match` (`all` or `any`) and `automation_conditions_attributes`, the conditions to add, change or remove. See [Conditions](https://developers.booqable.com/v4.html#automations-conditions). 
`data[attributes][description]` | **string** <br>What the automation is for. 
`data[attributes][enabled]` | **boolean** <br>Whether the automation runs. An automation is created switched off unless this is `true`. Switching it on can be refused when the plan's limit of active automations is reached. 
`data[attributes][match]` | **string** <br>How the condition groups combine: `all` needs every group to match, `any` needs one. Defaults to `all`.<br> One of: `all`, `any`.
`data[attributes][name]` | **string** <br>Name of the automation, unique within the company regardless of case. At most 80 characters. 


### Includes

This request accepts the following includes:

<ul>
  <li><code>automation_actions</code></li>
  <li>
    <code>automation_condition_groups</code>
    <ul>
      <li><code>automation_conditions</code></li>
    </ul>
  </li>
</ul>


## Delete an automation


> How to delete an automation:

```shell
  curl --request DELETE
       --url 'https://example.booqable.com/api/4/automations/ac0f9556-d771-47f2-8c86-9520dd145cc8'
       --header 'content-type: application/json'
```

> A 200 status response looks like this:

```json
  {
    "data": {
      "id": "ac0f9556-d771-47f2-8c86-9520dd145cc8",
      "type": "automations",
      "attributes": {
        "created_at": "2028-09-25T16:32:02.000000+00:00",
        "updated_at": "2028-09-25T16:32:02.000000+00:00",
        "name": "Pickup reminder",
        "description": null,
        "enabled": false,
        "match": "all"
      },
      "relationships": {}
    },
    "meta": {}
  }
```

### HTTP Request

`DELETE /api/4/automations/{id}`

### Request params

This request accepts the following parameters:

Name | Description
-- | --
`fields[]` | **array** <br>List of comma separated fields to include instead of the default fields. `?fields[automations]=created_at,updated_at,name`


### Includes

This request does not accept any includes