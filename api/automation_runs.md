# Automation runs

An automation run records an [Automation](https://developers.booqable.com/v4.html#automations) acting on an [Order](https://developers.booqable.com/v4.html#orders), or
declining to. An automation runs at most once for each order, so there is at most one run for
each automation and order. Runs are read-only: Booqable creates them, and deleting the automation
or the order deletes its runs.

A scheduled automation records its run as `pending` shortly before `due_at`. An automation that
runs on an order change records its run when the change happens, without a `due_at`.

## Action results

`action_results` lists what happened, in the order it happened: one entry for each action that
finished, and one without a `type` when the run stopped early, before or between its actions.
Each entry has:

- `type`: the action's type, such as `send_emails`. See [Actions](https://developers.booqable.com/v4.html#automations-actions).
- `status`: `successful`, `failed` or `skipped`.
- `reason_key`: why, when there is more to say than the status.
- `reason_args`: details for some reasons, such as `{ "errors": ["..."] }`.
- `email_id`, `payment_id` or `document_id`: the [Email](https://developers.booqable.com/v4.html#emails), [Payment](https://developers.booqable.com/v4.html#payments) or
  [Document](https://developers.booqable.com/v4.html#documents) the action made.

Reason | Meaning
-- | --
`automation_disabled` | The automation was switched off before the run
`company_not_allowed` | The company can't run automations, for example during a trial
`rescheduled` | The rental dates changed with too little time left
`too_late` | It was too late to run
`no_longer_matches` | The order no longer matched the conditions
`interrupted` | The run stopped before it finished; actions not listed may not have happened
`not_supported_yet` | The action can't run yet
`no_recipient` | The customer has no email address
`email_invalid` | The email could not be created, for example past the sending limits
`email_not_delivered` | The email could not be delivered
`earlier_action_incomplete` | The email wasn't sent because another action didn't go through
`payment_request_created` | The payment request was created
`no_payment_provider` | No payment provider is connected
`no_payment_methods` | No payment method supports the company's currency
`amount_below_minimum` | The amount is below the payment provider's minimum
`no_customer` | The order has no customer to bill
`nothing_to_pay` | Nothing was left to pay
`tags_added` | Tags were added to the order
`already_tagged` | The order already had the tags
`order_invalid` | The order could not be saved
`customer_tags_added` | Tags were added to the customer
`customer_already_tagged` | The customer already had the tags
`customer_invalid` | The customer could not be saved
`nobody_to_tag` | The order has no customer to tag
`invoice_finalized` | The invoice was finalized
`nothing_to_invoice` | Nothing was left to invoice
`invoice_not_finalized` | The invoice could not be finalized
`quote_created` | The quote was created
`quote_not_created` | The quote could not be created
`contract_created` | The contract was created
`contract_not_created` | The contract could not be created
`order_closed` | The order is canceled or archived
`pricing_disabled` | Pricing is switched off, so there is nothing to quote

New reasons may be added.

## Relationships
Name | Description
-- | --
`automation` | **[Automation](https://developers.booqable.com/v4.html#automations)** `required`<br>The [Automation](https://developers.booqable.com/v4.html#automations) that ran. 
`order` | **[Order](https://developers.booqable.com/v4.html#orders)** `required`<br>The [Order](https://developers.booqable.com/v4.html#orders) the automation ran for. 


Check matching attributes under [Fields](https://developers.booqable.com/v4.html#automation-runs-fields) to see which relations can be written.
<br/ >
Check each individual operation to see which relations can be included as a sideload.
## Fields

 Name | Description
-- | --
`action_results` | **array** `readonly`<br>What happened, one entry for each action. See [Action results](https://developers.booqable.com/v4.html#automation-runs-action-results). 
`automation_id` | **uuid** `readonly`<br>The [Automation](https://developers.booqable.com/v4.html#automations) that ran. 
`created_at` | **datetime** `readonly`<br>When the resource was created.
`due_at` | **datetime** `readonly` `nullable`<br>When a scheduled run is due, or `null` for a run started by an order change.<br>Date and time at the company's location, with no time zone conversion applied, as the order's `starts_at`. See [Rental Period and Time Zones](https://developers.booqable.com/v4.html#orders-rental-period-and-time-zones). 
`id` | **uuid** `readonly`<br>Primary key.
`order_id` | **uuid** `readonly`<br>The [Order](https://developers.booqable.com/v4.html#orders) the automation ran for. 
`ran_at` | **datetime** `readonly` `nullable`<br>When the run finished, or `null` while it is `pending` or `running`. Unlike `due_at`, a real moment in UTC, so the two differ by the company's time zone offset. 
`status` | **enum** `readonly`<br>Where the run is. `pending` and `running` change. A finished run still changes when one of its emails can't be delivered: that entry in `action_results` becomes `failed` with `email_not_delivered`, and the status follows, such as `successful` becoming `partially_successful`.<br>`pending` - Waiting to run<br>`running` - Performing its actions<br>`successful` - At least one action went through, and none failed<br>`partially_successful` - Some actions went through, and an action or the run itself failed, such as `interrupted`<br>`failed` - Nothing went through, and an action or the run itself failed, such as `too_late`<br>`skipped` - Nothing went through or failed: there was nothing to do, or the run no longer applied, such as `no_longer_matches`<br> One of: `pending`, `running`, `successful`, `partially_successful`, `skipped`, `failed`.
`updated_at` | **datetime** `readonly`<br>When the resource was last updated.


## List automation runs

Runs are listed newest first. Filter on `automation_id` for the runs of one automation, or on
`order_id` for what automations did to one order.

> How to fetch the runs of an automation, with their orders and customers:

```shell
  curl --get 'https://example.booqable.com/api/4/automation_runs'
       --header 'content-type: application/json'
       --data-urlencode 'fields[customers]=name,email'
       --data-urlencode 'fields[orders]=number,customer_id'
       --data-urlencode 'filter[automation_id]=d9ad1d0b-6826-4ec0-86ca-a42ed8064074'
       --data-urlencode 'include=order.customer'
```

> A 200 status response looks like this:

```json
  {
    "data": [
      {
        "id": "37153c0c-14c3-46df-8b8a-4dacf2bd6b46",
        "type": "automation_runs",
        "attributes": {
          "created_at": "2023-10-10T13:52:00.000000+00:00",
          "updated_at": "2023-10-10T13:52:00.000000+00:00",
          "status": "skipped",
          "action_results": [
            {
              "status": "skipped",
              "reason_key": "no_longer_matches"
            }
          ],
          "due_at": "2023-10-10T16:02:00.000000+00:00",
          "ran_at": "2023-10-10T14:02:00.000000+00:00",
          "automation_id": "d9ad1d0b-6826-4ec0-86ca-a42ed8064074",
          "order_id": "b3dd256e-ff8f-4934-8f60-8095e68a0367"
        },
        "relationships": {
          "order": {
            "data": {
              "type": "orders",
              "id": "b3dd256e-ff8f-4934-8f60-8095e68a0367"
            }
          }
        }
      },
      {
        "id": "2ad8ef34-a331-46da-8444-c622f46dc474",
        "type": "automation_runs",
        "attributes": {
          "created_at": "2023-10-09T13:52:00.000000+00:00",
          "updated_at": "2023-10-09T13:52:00.000000+00:00",
          "status": "successful",
          "action_results": [
            {
              "type": "send_emails",
              "status": "successful",
              "email_id": "da5191d8-f48d-42f3-84db-2fb58745b83b"
            }
          ],
          "due_at": "2023-10-09T16:02:00.000000+00:00",
          "ran_at": "2023-10-09T14:02:00.000000+00:00",
          "automation_id": "d9ad1d0b-6826-4ec0-86ca-a42ed8064074",
          "order_id": "28f2f8ab-1006-4016-80e5-3b226d1296cb"
        },
        "relationships": {
          "order": {
            "data": {
              "type": "orders",
              "id": "28f2f8ab-1006-4016-80e5-3b226d1296cb"
            }
          }
        }
      }
    ],
    "included": [
      {
        "id": "b3dd256e-ff8f-4934-8f60-8095e68a0367",
        "type": "orders",
        "attributes": {
          "number": 1043,
          "customer_id": "c9fc6aa6-f7bd-4c75-8522-68a3b383db98"
        },
        "relationships": {
          "customer": {
            "data": {
              "type": "customers",
              "id": "c9fc6aa6-f7bd-4c75-8522-68a3b383db98"
            }
          }
        }
      },
      {
        "id": "28f2f8ab-1006-4016-80e5-3b226d1296cb",
        "type": "orders",
        "attributes": {
          "number": 1042,
          "customer_id": "ecada688-6392-41dd-8b91-cf33cd1de8fd"
        },
        "relationships": {
          "customer": {
            "data": {
              "type": "customers",
              "id": "ecada688-6392-41dd-8b91-cf33cd1de8fd"
            }
          }
        }
      },
      {
        "id": "c9fc6aa6-f7bd-4c75-8522-68a3b383db98",
        "type": "customers",
        "attributes": {
          "name": "Jane Doe",
          "email": "jane@doe.test"
        },
        "relationships": {}
      },
      {
        "id": "ecada688-6392-41dd-8b91-cf33cd1de8fd",
        "type": "customers",
        "attributes": {
          "name": "John Doe",
          "email": "john@doe.test"
        },
        "relationships": {}
      }
    ],
    "meta": {}
  }
```

### HTTP Request

`GET /api/4/automation_runs`

### Request params

This request accepts the following parameters:

Name | Description
-- | --
`fields[]` | **array** <br>List of comma separated fields to include instead of the default fields. `?fields[automation_runs]=created_at,updated_at,status`
`filter` | **hash** <br>The filters to apply `?filter[attribute][eq]=value`
`include` | **string** <br>List of comma seperated relationships to sideload. `?include=order`
`meta` | **hash** <br>Metadata to send along. `?meta[total][]=count`
`page[number]` | **string** <br>The page to request.
`page[size]` | **string** <br>The amount of items per page.
`sort` | **string** <br>How to sort the data. `?sort=attribute1,-attribute2`


### Filters

This request can be filtered on:

Name | Description
-- | --
`action_results` | **array** <br>`eq`
`automation_id` | **uuid** <br>`eq`, `not_eq`
`created_at` | **datetime** <br>`eq`, `not_eq`, `gt`, `gte`, `lt`, `lte`
`due_at` | **datetime** <br>`eq`, `not_eq`, `gt`, `gte`, `lt`, `lte`
`id` | **uuid** <br>`eq`, `not_eq`
`order_id` | **uuid** <br>`eq`, `not_eq`
`ran_at` | **datetime** <br>`eq`, `not_eq`, `gt`, `gte`, `lt`, `lte`
`status` | **enum** <br>`eq`
`updated_at` | **datetime** <br>`eq`, `not_eq`, `gt`, `gte`, `lt`, `lte`


### Meta

Results can be aggregated on:

Name | Description
-- | --
`total` | **array** <br>`count`


### Includes

This request accepts the following includes:

<ul>
  <li>
    <code>order</code>
    <ul>
      <li><code>customer</code></li>
    </ul>
  </li>
</ul>

