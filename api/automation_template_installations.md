# Automation template installations

Installs an [AutomationTemplate](https://developers.booqable.com/v4.html#automation-templates): creates the [Automation](https://developers.booqable.com/v4.html#automations) it
describes, switched off so it can be reviewed before it runs. The automation is named after the
template, with ` (copy)`, or ` (copy 2)` and so on, while that name is taken.

A template that sends an email also creates that [EmailTemplate](https://developers.booqable.com/v4.html#email-templates), unless an
earlier installation already did; then the automation sends the existing one, with any changes
made to it since.

## Relationships
Name | Description
-- | --
`new_automation` | **[Automation](https://developers.booqable.com/v4.html#automations)** `required`<br>The [Automation](https://developers.booqable.com/v4.html#automations) the installation created. 


Check matching attributes under [Fields](https://developers.booqable.com/v4.html#automation-template-installations-fields) to see which relations can be written.
<br/ >
Check each individual operation to see which relations can be included as a sideload.
## Fields

 Name | Description
-- | --
`automation_template_id` | **string** <br>The `id` of the [AutomationTemplate](https://developers.booqable.com/v4.html#automation-templates) to install. An unknown `id` answers `422`. 
`id` | **uuid** `readonly`<br>Primary key.
`new_automation_id` | **uuid** `readonly`<br>The [Automation](https://developers.booqable.com/v4.html#automations) the installation created. 


## Install an automation template


> How to install an automation template:

```shell
  curl --request POST
       --url 'https://example.booqable.com/api/4/automation_template_installations'
       --header 'content-type: application/json'
       --data '{
         "data": {
           "type": "automation_template_installations",
           "attributes": {
             "automation_template_id": "create_contract_when_reserved"
           }
         }
       }'
```

> A 201 status response looks like this:

```json
  {
    "data": {
      "id": "9bdf1cb5-1380-40dd-815f-7fdc767800d4",
      "type": "automation_template_installations",
      "attributes": {
        "automation_template_id": "create_contract_when_reserved",
        "new_automation_id": "ad2226f2-7b35-4057-80c2-2889ffb3dbef"
      },
      "relationships": {}
    },
    "meta": {}
  }
```

### HTTP Request

`POST /api/4/automation_template_installations`

### Request params

This request accepts the following parameters:

Name | Description
-- | --
`fields[]` | **array** <br>List of comma separated fields to include instead of the default fields. `?fields[automation_template_installations]=automation_template_id,new_automation_id`


### Request body

This request accepts the following body:

Name | Description
-- | --
`data[attributes][automation_template_id]` | **string** <br>The `id` of the [AutomationTemplate](https://developers.booqable.com/v4.html#automation-templates) to install. An unknown `id` answers `422`. 


### Includes

This request does not accept any includes