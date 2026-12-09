# Report rentals

Report on how rental products are performing. The report is filterable by date
and can be requested by one of the following revenue types:
`invoices`, `orders`.

`stats[collection_id]=count` returns the number of products each collection would report on its own.
These counts apply every other filter but ignore `collection_id`.

<aside class="notice">
  Availability of this report depends on the current pricing plan.
</aside>

## Relationships
Name | Description
-- | --
`product` | **[Product](#products)** `required`<br>The rental [Product](#products) whose performance is reported.


Check matching attributes under [Fields](#report-rentals-fields) to see which relations can be written.
<br/ >
Check each individual operation to see which relations can be included as a sideload.
## Fields

 Name | Description
-- | --
`charge_duration_in_seconds` | **integer** `readonly`<br>How many seconds were charged.
`created_at` | **datetime** `readonly`<br>When the resource was created.
`downtime_count` | **integer** `readonly`<br>How many downtimes occurred for this product during the period.
`downtime_duration_in_seconds` | **integer** `readonly`<br>Total duration in seconds that this product was in downtime during the period.
`id` | **uuid** `readonly`<br>Primary key.
`name` | **string** `readonly`<br>Product name.
`product_id` | **uuid** <br>The rental [Product](#products) whose performance is reported.
`profit_in_cents` | **integer** `readonly` `nullable`<br>Profit during period, calculated as revenue minus the purchase cost. 
`purchase_cost_in_cents` | **integer** `readonly` `nullable`<br>The total purchase cost of all stock held during the reporting period.
`quantity` | **integer** `readonly`<br>Quantity in stock during period.
`rent_duration_in_seconds` | **integer** `readonly`<br>How many seconds the product was rented out.
`rented_count` | **integer** `readonly`<br>How many times the product was rented out.
`revenue_in_cents` | **integer** `readonly`<br>Revenue during period.
`roi_percentage` | **float** `readonly` `nullable`<br>Return on investment in percentage points, calculated as (profit divided by purchase cost) multiplied by 100. 


## List performance for rental products


> How to fetch performance for products:

```shell
  curl --get 'https://example.booqable.com/api/4/report_rentals'
       --header 'content-type: application/json'
       --data-urlencode 'filter[from]=2019-11-20T14:14:00.000000+00:00'
       --data-urlencode 'filter[till]=2019-11-26T14:13:00.000000+00:00'
```

> A 200 status response looks like this:

```json
  {
    "data": [
      {
        "id": "ea8dd06c-43e0-4211-8e56-7e9d41e46f35",
        "type": "report_rentals",
        "attributes": {
          "created_at": "2019-11-25T21:37:00.000000+00:00",
          "name": "Product 1000063",
          "charge_duration_in_seconds": 14400,
          "rent_duration_in_seconds": 14400,
          "rented_count": 2,
          "downtime_count": 0,
          "downtime_duration_in_seconds": 0,
          "purchase_cost_in_cents": null,
          "revenue_in_cents": 4000,
          "profit_in_cents": null,
          "roi_percentage": null,
          "quantity": 10,
          "product_id": "c71a94f5-ca5b-4748-8f7a-ce7f18b4bb8a"
        },
        "relationships": {}
      }
    ],
    "meta": {}
  }
```

### HTTP Request

`GET /api/4/report_rentals`

### Request params

This request accepts the following parameters:

Name | Description
-- | --
`fields[]` | **array** <br>List of comma separated fields to include instead of the default fields. `?fields[report_rentals]=created_at,name,charge_duration_in_seconds`
`filter` | **hash** <br>The filters to apply `?filter[attribute][eq]=value`
`include` | **string** <br>List of comma seperated relationships to sideload. `?include=product`
`meta` | **hash** <br>Metadata to send along. `?meta[total][]=count`
`page[number]` | **string** <br>The page to request.
`page[size]` | **string** <br>The amount of items per page.
`sort` | **string** <br>How to sort the data. `?sort=attribute1,-attribute2`


### Filters

This request can be filtered on:

Name | Description
-- | --
`archived` | **boolean** <br>`eq`
`collection_id` | **uuid** <br>`eq`
`from` | **datetime** <br>`eq`
`location_id` | **uuid** <br>`eq`
`product_group_id` | **uuid** <br>`eq`
`product_id` | **uuid** <br>`eq`
`q` | **string** <br>`eq`
`revenue_type` | **string** <br>`eq`
`tag_list` | **array** <br>`eq`
`till` | **datetime** <br>`eq`
`tracking_type` | **string** <br>`eq`


### Meta

Results can be aggregated on:

Name | Description
-- | --
`collection_id` | **array** <br>`count`
`tag_list` | **array** <br>`count`
`total` | **array** <br>`count`
`tracking_type` | **array** <br>`count`


### Includes

This request accepts the following includes:

<ul>
  <li>
    <code>product</code>
    <ul>
      <li><code>photo</code></li>
    </ul>
  </li>
</ul>

