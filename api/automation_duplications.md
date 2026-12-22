# Automation duplications

Copies an [Automation](https://developers.booqable.com/v4.html#automations) with its conditions and actions. The copy is switched off
and named after the original with ` (copy)`, or ` (copy 2)` and so on while that name is taken.

## Relationships
Name | Description
-- | --
`new_automation` | **[Automation](https://developers.booqable.com/v4.html#automations)** `required`<br>The copy, a new [Automation](https://developers.booqable.com/v4.html#automations). 
`original_automation` | **[Automation](https://developers.booqable.com/v4.html#automations)** `required`<br>The [Automation](https://developers.booqable.com/v4.html#automations) to copy. 


Check matching attributes under [Fields](https://developers.booqable.com/v4.html#automation-duplications-fields) to see which relations can be written.
<br/ >
Check each individual operation to see which relations can be included as a sideload.
## Fields

 Name | Description
-- | --
`id` | **uuid** `readonly`<br>Primary key.
`new_automation_id` | **uuid** `readonly`<br>The copy, a new [Automation](https://developers.booqable.com/v4.html#automations). 
`original_automation_id` | **uuid** <br>The [Automation](https://developers.booqable.com/v4.html#automations) to copy. 


## Duplicate an automation


> How to duplicate an automation:

```shell
  curl --request POST
       --url 'https://example.booqable.com/api/4/automation_duplications'
       --header 'content-type: application/json'
       --data '{
         "data": {
           "type": "automation_duplications",
           "attributes": {
             "original_automation_id": "ea130dd6-5327-4f11-882a-47c4a08196a5"
           }
         },
         "include": "new_automation"
       }'
```

> A 201 status response looks like this:

```json
  {
    "data": {
      "id": "3b18d88a-11dd-46a5-8706-e6d8f4a6e710",
      "type": "automation_duplications",
      "attributes": {
        "original_automation_id": "ea130dd6-5327-4f11-882a-47c4a08196a5",
        "new_automation_id": "0f88dc9b-6e62-4382-86d1-7383ed62d727"
      },
      "relationships": {
        "new_automation": {
          "data": {
            "type": "automations",
            "id": "0f88dc9b-6e62-4382-86d1-7383ed62d727"
          }
        }
      }
    },
    "included": [
      {
        "id": "0f88dc9b-6e62-4382-86d1-7383ed62d727",
        "type": "automations",
        "attributes": {
          "created_at": "2017-03-18T02:03:13.000000+00:00",
          "updated_at": "2017-03-18T02:03:13.000000+00:00",
          "name": "Pickup reminder (copy)",
          "description": null,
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

`POST /api/4/automation_duplications`

### Request params

This request accepts the following parameters:

Name | Description
-- | --
`fields[]` | **array** <br>List of comma separated fields to include instead of the default fields. `?fields[automation_duplications]=original_automation_id,new_automation_id`
`include` | **string** <br>List of comma seperated relationships to sideload. `?include=original_automation,new_automation`


### Request body

This request accepts the following body:

Name | Description
-- | --
`data[attributes][original_automation_id]` | **uuid** <br>The [Automation](https://developers.booqable.com/v4.html#automations) to copy. 


### Includes

This request accepts the following includes:

<ul>
  <li><code>new_automation</code></li>
  <li><code>original_automation</code></li>
</ul>

