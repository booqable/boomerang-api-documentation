# Automation templates

Ready-made [Automations](https://developers.booqable.com/v4.html#automations) to install with
[AutomationTemplateInstallations](https://developers.booqable.com/v4.html#automation-template-installations). Names and descriptions are
in the employee's language, and use the company's own terms for orders, customers and rental
dates.

Each template lists the automation it would create in the same shape the automation endpoints
take, so it can also serve as an example. One difference: a `send_emails` action names the email
it would create in `email_template_name` instead of an `email_template_id`.

## Fields

 Name | Description
-- | --
`automation_actions_attributes` | **array** `readonly`<br>The actions the automation gets. See [Actions](https://developers.booqable.com/v4.html#automations-actions). 
`automation_condition_groups_attributes` | **array** `readonly`<br>The condition groups the automation gets, each with its `match` and `automation_conditions_attributes`. See [Conditions](https://developers.booqable.com/v4.html#automations-conditions). 
`category` | **string** `readonly`<br>What the template is about.<br>One of: `payments`, `documents`, `reminders`, `follow_ups`. 
`description` | **string** `readonly`<br>What the automation does. 
`email_template` | **hash** `readonly` `nullable`<br>The email the template sends, with its `subject` and `body`: as the template writes it, or the company's own once an earlier installation created it. `null` for a template that sends no email. 
`id` | **string** `readonly`<br>Identifies the template, such as `collect_the_balance`. Pass it to [AutomationTemplateInstallations](https://developers.booqable.com/v4.html#automation-template-installations). 
`match` | **string** `readonly`<br>How the automation's condition groups combine. See [Conditions](https://developers.booqable.com/v4.html#automations-conditions).<br>One of: `all`, `any`. 
`name` | **string** `readonly`<br>Name of the automation the template creates. 


## List automation templates

Returns every template in one response, in a fixed order. Filters and sorting are not supported,
and paging is ignored.

> How to fetch the automation templates without their emails:

```shell
  curl --get 'https://example.booqable.com/api/4/automation_templates'
       --header 'content-type: application/json'
       --data-urlencode 'fields[automation_templates]=name,description,category,match,automation_condition_groups_attributes,automation_actions_attributes'
```

> A 200 status response looks like this:

```json
  {
    "data": [
      {
        "id": "collect_the_balance",
        "type": "automation_templates",
        "attributes": {
          "name": "Collect a balance",
          "description": "Emails a payment request link one week before the rental start date, excluding the security deposit.",
          "category": "payments",
          "match": "all",
          "automation_condition_groups_attributes": [
            {
              "match": "all",
              "automation_conditions_attributes": [
                {
                  "type": "order_starts",
                  "operator": "before",
                  "relative_amount": 7,
                  "relative_unit": "days"
                },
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
                  "type": "order_amount_authorizeds",
                  "operator": "eq",
                  "value_integer": 0
                }
              ]
            }
          ],
          "automation_actions_attributes": [
            {
              "type": "payment_requests",
              "payment_type": "charge",
              "order_amount_percentage": 100,
              "security_deposit_percentage": 0
            },
            {
              "type": "send_emails",
              "email_template_name": "Collect a balance"
            }
          ]
        }
      },
      {
        "id": "authorize_the_security_deposit",
        "type": "automation_templates",
        "attributes": {
          "name": "Authorize a security deposit",
          "description": "Requests an authorization for the security deposit two days before the rental starts, and emails a link to approve it.",
          "category": "payments",
          "match": "all",
          "automation_condition_groups_attributes": [
            {
              "match": "all",
              "automation_conditions_attributes": [
                {
                  "type": "order_starts",
                  "operator": "before",
                  "relative_amount": 2,
                  "relative_unit": "days"
                },
                {
                  "type": "order_statuses",
                  "operator": "eq",
                  "value_string": "reserved"
                },
                {
                  "type": "order_deposits",
                  "operator": "gt",
                  "value_integer": 0
                },
                {
                  "type": "order_deposit_authorizeds",
                  "operator": "eq",
                  "value_integer": 0
                },
                {
                  "type": "order_deposit_paids",
                  "operator": "eq",
                  "value_integer": 0
                }
              ]
            }
          ],
          "automation_actions_attributes": [
            {
              "type": "payment_requests",
              "payment_type": "authorize",
              "order_amount_percentage": 0,
              "security_deposit_percentage": 100
            },
            {
              "type": "send_emails",
              "email_template_name": "Authorize a security deposit"
            }
          ]
        }
      },
      {
        "id": "sign_before_pickup",
        "type": "automation_templates",
        "attributes": {
          "name": "Sign before pickup",
          "description": "Emails three days before the rental starts if a contract requiring a signature hasn’t been signed yet.",
          "category": "documents",
          "match": "all",
          "automation_condition_groups_attributes": [
            {
              "match": "all",
              "automation_conditions_attributes": [
                {
                  "type": "order_starts",
                  "operator": "before",
                  "relative_amount": 3,
                  "relative_unit": "days"
                },
                {
                  "type": "order_statuses",
                  "operator": "eq",
                  "value_string": "reserved"
                },
                {
                  "type": "order_contracts",
                  "operator": "present"
                },
                {
                  "type": "order_signed_contracts",
                  "operator": "blank"
                }
              ]
            }
          ],
          "automation_actions_attributes": [
            {
              "type": "send_emails",
              "email_template_name": "Sign before pickup"
            }
          ]
        }
      },
      {
        "id": "check_in_before_the_rental",
        "type": "automation_templates",
        "attributes": {
          "name": "Check in before the rental",
          "description": "Sends an email two weeks before the rental starts with order details, asking if any order changes are needed.",
          "category": "reminders",
          "match": "all",
          "automation_condition_groups_attributes": [
            {
              "match": "all",
              "automation_conditions_attributes": [
                {
                  "type": "order_starts",
                  "operator": "before",
                  "relative_amount": 14,
                  "relative_unit": "days"
                },
                {
                  "type": "order_statuses",
                  "operator": "eq",
                  "value_string": "reserved"
                }
              ]
            }
          ],
          "automation_actions_attributes": [
            {
              "type": "send_emails",
              "email_template_name": "Check in before the rental"
            }
          ]
        }
      },
      {
        "id": "pickup_or_delivery_reminder",
        "type": "automation_templates",
        "attributes": {
          "name": "Pickup or delivery reminder",
          "description": "Emails the day before the rental starts with the time, location or delivery address, and order details.",
          "category": "reminders",
          "match": "all",
          "automation_condition_groups_attributes": [
            {
              "match": "all",
              "automation_conditions_attributes": [
                {
                  "type": "order_starts",
                  "operator": "before",
                  "relative_amount": 1,
                  "relative_unit": "days"
                },
                {
                  "type": "order_statuses",
                  "operator": "eq",
                  "value_string": "reserved"
                }
              ]
            }
          ],
          "automation_actions_attributes": [
            {
              "type": "send_emails",
              "email_template_name": "Pickup or delivery reminder"
            }
          ]
        }
      },
      {
        "id": "return_reminder",
        "type": "automation_templates",
        "attributes": {
          "name": "Return reminder",
          "description": "Emails the day before the rental ends with the return location, and offers to extend it.",
          "category": "reminders",
          "match": "all",
          "automation_condition_groups_attributes": [
            {
              "match": "all",
              "automation_conditions_attributes": [
                {
                  "type": "order_stops",
                  "operator": "before",
                  "relative_amount": 1,
                  "relative_unit": "days"
                },
                {
                  "type": "order_statuses",
                  "operator": "eq",
                  "value_string": "started"
                }
              ]
            }
          ],
          "automation_actions_attributes": [
            {
              "type": "send_emails",
              "email_template_name": "Return reminder"
            }
          ]
        }
      },
      {
        "id": "overdue_return",
        "type": "automation_templates",
        "attributes": {
          "name": "Overdue return",
          "description": "Emails the day after the rental is due if it hasn’t been returned, and tags it overdue.",
          "category": "reminders",
          "match": "all",
          "automation_condition_groups_attributes": [
            {
              "match": "all",
              "automation_conditions_attributes": [
                {
                  "type": "order_stops",
                  "operator": "after",
                  "relative_amount": 1,
                  "relative_unit": "days"
                },
                {
                  "type": "order_statuses",
                  "operator": "eq",
                  "value_string": "started"
                }
              ]
            }
          ],
          "automation_actions_attributes": [
            {
              "type": "tag_orders",
              "tag_list": [
                "overdue"
              ]
            },
            {
              "type": "send_emails",
              "email_template_name": "Overdue return"
            }
          ]
        }
      },
      {
        "id": "thank_you_and_review",
        "type": "automation_templates",
        "attributes": {
          "name": "Thank you and review",
          "description": "Emails the day after a rental ends with a link to leave a review if all items are returned.",
          "category": "follow_ups",
          "match": "all",
          "automation_condition_groups_attributes": [
            {
              "match": "all",
              "automation_conditions_attributes": [
                {
                  "type": "order_stops",
                  "operator": "after",
                  "relative_amount": 1,
                  "relative_unit": "days"
                }
              ]
            },
            {
              "match": "any",
              "automation_conditions_attributes": [
                {
                  "type": "order_statuses",
                  "operator": "eq",
                  "value_string": "stopped"
                },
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
              "email_template_name": "Thank you and review"
            }
          ]
        }
      },
      {
        "id": "welcome_a_first_time_customer",
        "type": "automation_templates",
        "attributes": {
          "name": "Welcome a first-time customer",
          "description": "Sends a welcome email when a first rental is reserved, with information about the rental process.",
          "category": "follow_ups",
          "match": "all",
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
                  "type": "customer_order_counts",
                  "operator": "eq",
                  "value_integer": 1
                },
                {
                  "type": "customer_presences",
                  "operator": "present"
                }
              ]
            }
          ],
          "automation_actions_attributes": [
            {
              "type": "send_emails",
              "email_template_name": "Welcome a first-time customer"
            }
          ]
        }
      },
      {
        "id": "request_payment_when_reserved",
        "type": "automation_templates",
        "attributes": {
          "name": "Request payment when reserved",
          "description": "Emails a payment request for the full amount (excluding the deposit) upon reservation, if no payment has been made or authorized.",
          "category": "payments",
          "match": "all",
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
                  "type": "customer_presences",
                  "operator": "present"
                },
                {
                  "type": "order_amount_dues",
                  "operator": "gt",
                  "value_integer": 0
                },
                {
                  "type": "order_amount_paids",
                  "operator": "eq",
                  "value_integer": 0
                },
                {
                  "type": "order_amount_authorizeds",
                  "operator": "eq",
                  "value_integer": 0
                }
              ]
            }
          ],
          "automation_actions_attributes": [
            {
              "type": "payment_requests",
              "payment_type": "charge",
              "order_amount_percentage": 100,
              "security_deposit_percentage": 0
            },
            {
              "type": "send_emails",
              "email_template_name": "Request payment when reserved"
            }
          ]
        }
      },
      {
        "id": "create_contract_when_reserved",
        "type": "automation_templates",
        "attributes": {
          "name": "Create contract when reserved",
          "description": "Makes a contract upon reservation, unless there is one already. Changes to the contract after it is sent won't update it.",
          "category": "documents",
          "match": "all",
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
                  "type": "order_contracts",
                  "operator": "blank"
                }
              ]
            }
          ],
          "automation_actions_attributes": [
            {
              "type": "create_contracts"
            }
          ]
        }
      }
    ],
    "meta": {}
  }
```

### HTTP Request

`GET /api/4/automation_templates`

### Request params

This request accepts the following parameters:

Name | Description
-- | --
`fields[]` | **array** <br>List of comma separated fields to include instead of the default fields. `?fields[automation_templates]=name,description,category`
`filter` | **hash** <br>The filters to apply `?filter[attribute][eq]=value`
`meta` | **hash** <br>Metadata to send along. `?meta[total][]=count`
`page[number]` | **string** <br>The page to request.
`page[size]` | **string** <br>The amount of items per page.
`sort` | **string** <br>How to sort the data. `?sort=attribute1,-attribute2`


### Meta

Results can be aggregated on:

Name | Description
-- | --
`total` | **array** <br>`count`


### Includes

This request does not accept any includes