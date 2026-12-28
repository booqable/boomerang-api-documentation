# Orders

Orders are the heart of every rental operation. They hold configuration and information about:

- The customer
  <br/>When assigning a customer to an order, the order will inherit the tax region and deposit from the customer.
- Pricing and taxes
- Deposits
- Rental period and location
  <br/>Changing these can lead to shortage, and the update will be blocked by a warning or error.
  A shortage warning can be confirmed by setting the `confirm_shortage` attribute to `true`.
- Shortages
- Payment status

## Statuses

<aside class="warning">
  The <code>draft</code> status used to be named <code>concept</code>.
  This value is still returned by older APIs and v1 webhooks.
</aside>


- `new` Means the order is new, and invisible to anyone except the employee who created it.
- `draft` Does not influence availability.
- `reserved` Items on the order will be reserved and not available for other orders.
- `started` Means that the rental has started. In most cases this means items are out with a customer.
- `stopped` Items are available for other rentals again.
- `canceled` The order is canceled. Items will be available for other rentals.
- `archived` The order won't show up in default search results.

To book products on an order, use the [OrderFulfillment](https://developers.booqable.com/v4.html#order-fulfillments) API to
submit `book_product`, `book_stock_items`, and `book_bundle` actions.

Products can be booked on an Order in any status except for `canceled` and `archived`.
A `stopped` order will transition back to `started` when additional products are booked.

## Status Transitions and Workflow

Orders typically follow this workflow:

1. `new` → `draft` through [OrderStatusTransition](https://developers.booqable.com/v4.html#order-status-transitions)
2. `draft` → `reserved` through [OrderStatusTransition](https://developers.booqable.com/v4.html#order-status-transitions)
3. `reserved` → `started` (pickup/delivery) through [OrderFulfillment](https://developers.booqable.com/v4.html#order-fulfillments)
4. `started` → `stopped` (return/completion) through [OrderFulfillment](https://developers.booqable.com/v4.html#order-fulfillments)
5. `stopped` → `archived` through [OrderStatusTransition](https://developers.booqable.com/v4.html#order-status-transitions)

[Booking](https://developers.booqable.com/v4.html#order-fulfillments) products usually happens when an order is in the `new` or `draft` state,
but technically booking is possible in any state except for `canceled` and `archived`. When booking
additional products on a `reserved`, `started` or `stopped` order, the products are immediately reserved.
When booking products on a `stopped` order, the order reverts to the `started` state.

The `draft` and `reserved` states can be skipped.
An order can go from `new` to `started` directly when products or stock items are picked up.

## Rental Period and Time Zones

`starts_at` and `stops_at` are the date and time at the company's location, with no time zone conversion
applied. They are written using UTC notation.
`2026-07-01T10:00:00Z` means 10:00 at the company's location, whatever the company's time zone is.
Send these values with a `Z` suffix or without an offset, and do not convert them to real UTC.
When writing, an offset such as `+02:00` is ignored and the time is kept as written:
`2026-07-01T10:00:00+02:00` is stored as `2026-07-01T10:00:00Z`.
Filters still convert the offset, so `filter[starts_at]` with that same string compares against
`2026-07-01T08:00:00Z`. Use the `Z` form in filters.

Responses return these values as `...+00:00`. Record timestamps such as `created_at` and `updated_at`
are real UTC instants and cannot be compared to rental dates directly.
See [Dates and time zones](https://developers.booqable.com/v4.html#introduction-dates-and-time-zones) for the convention across the API.

## Searching

`filter[q]` searches orders by order number (exact match), customer name, e-mail and address, tags,
and the values of custom fields ([Properties](https://developers.booqable.com/v4.html#properties)). Use it to look an order up by a reference
you stored in a custom field or tag.

## How to Build a Booking Flow

When building a custom integration that creates orders and reserves inventory,
follow these steps:

<aside class="warning">
  Do <strong>not</strong> use the <a href="#lines">Lines</a> resource to add products to an order.
  Lines created through the Lines resource are custom charge lines and
  <strong>do not allocate inventory</strong>.
  Use <a href="#order-fulfillments">OrderFulfillment</a> to book products.
</aside>

1. **Create an Order** using `POST /api/4/orders` with `starts_at` and `stops_at` to define
   the rental period. Optionally assign a [Customer](https://developers.booqable.com/v4.html#customers) and set the initial status
   to `new` or `draft`.

2. **Book products onto the Order** using `POST /api/4/order_fulfillments` with one of the
   booking actions: `book_product`, `book_stock_items`, or `book_bundle`. This creates
   [Plannings](https://developers.booqable.com/v4.html#plannings) and [Lines](https://developers.booqable.com/v4.html#lines) that allocate inventory and affect product
   availability. See [OrderFulfillment](https://developers.booqable.com/v4.html#order-fulfillments) for details on each action.

3. **Set custom prices** (optional) if you calculate prices outside Booqable. To use your
   own price instead of Booqable's, update each [Line](https://developers.booqable.com/v4.html#lines) with `PUT /api/4/lines/{id}`,
   sending only `price_each_in_cents`; this switches the Line to manual pricing, so Booqable
   will not automatically recalculate it.
   Add `?include=changed_lines` to the booking request in step 2 to get the created Line ids.
   For bundles, set the price on each component (child) Line the same way — the parent bundle Line's total is the sum of its components.

4. **Reserve the Order** using `POST /api/4/order_status_transitions` with
   `transition_to: "reserved"`. This finalizes the availability: items become unavailable
   for other orders during the rental period, and the order receives a unique order number.

5. **Start and stop items** (optional) when the rental begins and ends. Use
   [OrderFulfillment](https://developers.booqable.com/v4.html#order-fulfillments) with `start_product`, `start_stock_items`,
   `stop_product`, or `stop_stock_items` actions. The order status transitions to `started`
   and `stopped` automatically as items are picked up and returned.

## Shortage Handling

Shortage is reported through `location_shortage`, which is `true` when the requested items are not available at the order's pickup location (`start_location`).

The `shortage` attribute is **deprecated**: it duplicates `location_shortage` and is being phased out. Use `location_shortage` instead.

When updating an order causes a shortage, you'll receive an error response with details about the shortage. To confirm and proceed despite the shortage, include `confirm_shortage: true` in your update request.

## Fulfillment Types

Orders can have different fulfillment types that define how items are provided to customers:
- `pickup`: Customer collects items from a location
- `delivery`: Items are delivered to the customer

The fulfillment type affects address requirements, delivery costs, and order processing.

## Payment Statuses

The `payment_status` field indicates the current payment state:
- `paid`: All order amounts have been paid
- `partially_paid`: Some payments have been made but the full amount is not yet paid
- `overpaid`: More has been paid than required
- `payment_due`: Payment is still required
- `process_deposit`: A deposit needs to be processed

## Deposit Handling

Deposits can be calculated and applied in different ways:
- `none`: No deposit is required
- `percentage`: Deposit is a percentage of the item prices
- `percentage_total`: Deposit is a percentage of the total order amount
- `fixed`: Deposit is a fixed amount

The `deposit_value` field determines the percentage or fixed amount, and various deposit-related fields track payment and refund status.

## Setting Delivery and Billing Addresses

Delivery and billing addresses are stored as [Properties](https://developers.booqable.com/v4.html#properties) of type `address` that belong to the order.
The `delivery_address` and `billing_address` attributes are **read-only** and display formatted address strings
for easy display in templates and interfaces.

To set addresses, you have two main approaches:

### Method 1: Reference Existing Address Properties

If you already have address properties (e.g., saved to a customer), reference them directly:

```json
{
  "data": {
    "type": "orders",
    "attributes": {
      "customer_id": "customer-uuid-here",
      "fulfillment_type": "delivery",
      "delivery_address_property_id": "address-property-uuid-here",
      "billing_address_property_id": "billing-address-property-uuid-here",
      "starts_at": "2025-01-01T10:00:00Z",
      "stops_at": "2025-01-03T10:00:00Z"
    }
  }
}
```

This approach is recommended when reusing existing addresses and provides full control over address validation.

### Method 2: Create Addresses Inline

Create address properties as part of the order using `properties_attributes`. This is convenient for one-off orders:

```json
{
  "data": {
    "type": "orders",
    "attributes": {
      "customer_id": "customer-uuid-here",
      "fulfillment_type": "delivery",
      "starts_at": "2025-01-01T10:00:00Z",
      "stops_at": "2025-01-03T10:00:00Z",
      "properties_attributes": [
        {
          "identifier": "delivery_address",
          "name": "Delivery Address",
          "property_type": "address",
          "address1": "123 Main Street",
          "address2": "Apt 4B",
          "city": "Springfield",
          "region": "IL",
          "zipcode": "62701",
          "country": "United States"
        },
        {
          "identifier": "billing_address",
          "name": "Billing Address",
          "property_type": "address",
          "address1": "456 Business Ave",
          "city": "Springfield",
          "region": "IL",
          "zipcode": "62702",
          "country": "United States"
        }
      ]
    }
  }
}
```

**Automatic Linking:** When you create address properties with `identifier` set to `delivery_address` or `billing_address`,
the order automatically links to them via `delivery_address_property_id` and `billing_address_property_id`.

**Required fields for address properties:**
- `identifier`: Must be `delivery_address` or `billing_address` for automatic linking
- `name`: Descriptive name for the address
- `property_type`: Must be set to `address`
- `address1`: Primary street address
- `city`: City name
- `zipcode`: Postal code
- `country`: Country name (or `country_id` for precision)

**Optional but recommended:**
- `region`: State/province (or `province_id` for precision)
- `address2`: Secondary address line (apartment, suite, etc.)

Address validation requirements vary by country. For international orders, consider using `country_id` and `province_id`
instead of string values for more reliable address handling. See the [Properties](https://developers.booqable.com/v4.html#properties) documentation for complete field details.

## Relationships
Name | Description
-- | --
`barcode` | **[Barcode](https://developers.booqable.com/v4.html#barcodes)** `optional`<br>The QR code automatically generated for this Order. 
`coupon` | **[Coupon](https://developers.booqable.com/v4.html#coupons)** `optional`<br>The [Coupon](https://developers.booqable.com/v4.html#coupons) added to this Order. 
`customer` | **[Customer](https://developers.booqable.com/v4.html#customers)** `optional`<br>The [Customer](https://developers.booqable.com/v4.html#customers) this Order is for. 
`documents` | **[Documents](https://developers.booqable.com/v4.html#documents)** `hasmany`<br>[Documents](https://developers.booqable.com/v4.html#documents) (quotes, contracts, invoices) related to this order. 
`lines` | **[Lines](https://developers.booqable.com/v4.html#lines)** `hasmany`<br>All the [Lines](https://developers.booqable.com/v4.html#lines) of this Order. There is an automatically generated line for every Planning. In addition there can be manually added lines for custom charges, deposit holds and sections. 
`notes` | **[Notes](https://developers.booqable.com/v4.html#notes)** `hasmany`<br>[Notes](https://developers.booqable.com/v4.html#notes) about this Order. 
`order_delivery_rate` | **[Order delivery rate](https://developers.booqable.com/v4.html#order-delivery-rates)** `optional`<br>Information about the cost of delivery for this Order. 
`payments` | **[Payments](https://developers.booqable.com/v4.html#payments)** `hasmany`<br>[Payments](https://developers.booqable.com/v4.html#payments) (charges, authorizations, refunds) related to this order. 
`plannings` | **[Plannings](https://developers.booqable.com/v4.html#plannings)** `hasmany`<br>The [Plannings](https://developers.booqable.com/v4.html#plannings) for this Order, containing the booked quantities and current status for all Products on this Order. 
`properties` | **[Properties](https://developers.booqable.com/v4.html#properties)** `hasmany`<br>Custom but structured data added to this Order. Both Properties linked to [DefaultProperties](https://developers.booqable.com/v4.html#default-properties), and one-off Properties can be added to orders. Properties of Orders can be updated in bulk by writing to the `properties_attributes` attribute. 
`start_location` | **[Location](https://developers.booqable.com/v4.html#locations)** `required`<br>The [Location](https://developers.booqable.com/v4.html#locations) where the customer will pick up the items. 
`stock_item_plannings` | **[Stock item plannings](https://developers.booqable.com/v4.html#stock-item-plannings)** `hasmany`<br>The [StockItemPlannings](https://developers.booqable.com/v4.html#stock-item-plannings) planned on this Order, and their current status. 
`stop_location` | **[Location](https://developers.booqable.com/v4.html#locations)** `required`<br>The [Location](https://developers.booqable.com/v4.html#locations) where the customer will return the items. 
`tax_region` | **[Tax region](https://developers.booqable.com/v4.html#tax-regions)** `optional`<br>[TaxRegion](https://developers.booqable.com/v4.html#tax-regions) applied to this Order. 
`tax_values` | **[Tax values](https://developers.booqable.com/v4.html#tax-values)** `hasmany`<br>The taxes calculated for this order. There is one [TaxValue](https://developers.booqable.com/v4.html#tax-values) for each applicable [TaxRate](https://developers.booqable.com/v4.html#tax-rates). 


Check matching attributes under [Fields](https://developers.booqable.com/v4.html#orders-fields) to see which relations can be written.
<br/ >
Check each individual operation to see which relations can be included as a sideload.
## Fields

 Name | Description
-- | --
`amount_in_cents` | **integer** `readonly`<br>The rental amount excluding taxes. 
`amount_paid_in_cents` | **integer** `readonly`<br>The portion of the rental amount that has been paid. 
`amount_to_be_paid_in_cents` | **integer** `readonly`<br>The portion of the rental amount that still needs to be paid. 
`billing_address_property_id` | **uuid** <br>The UUID of the address [Property](https://developers.booqable.com/v4.html#properties) to use as the billing address. The property must be of type `address` and should belong either to the order or to the customer.<br>See [Setting Delivery and Billing Addresses](https://developers.booqable.com/v4.html#orders-setting-delivery-and-billing-addresses) for details on how to set addresses. 
`confirm_shortage` | **boolean** `writeonly`<br>When set to `true`, this confirms a shortage warning during an update operation. Use this parameter when you receive a shortage warning but want to proceed with the update despite the shortage. Overriding shortage is only possible when the affected [ProductGroup](https://developers.booqable.com/v4.html#product-groups) is configured to allow shortage. 
`coupon_discount_in_cents` | **integer** `readonly`<br>Coupon discount (incl. or excl. taxes based on `tax_strategy`). 
`coupon_errors` | **hash** `readonly` `nullable`<br>Validation errors for the last coupon applied to the order. Contains the coupon identifier and error codes explaining why the coupon was invalidated. 
`coupon_id` | **uuid** `nullable`<br>The [Coupon](https://developers.booqable.com/v4.html#coupons) added to this Order. 
`created_at` | **datetime** `readonly`<br>When the resource was created.
`customer_id` | **uuid** `nullable`<br>The [Customer](https://developers.booqable.com/v4.html#customers) this Order is for. 
`delivery_address` | **string** `nullable`<br>**Read-only.** A formatted string representation of the delivery address. This attribute cannot be written to directly.<br>To set the delivery address, use either `delivery_address_property_id` to reference an existing address [Property](https://developers.booqable.com/v4.html#properties), or use `properties_attributes` to create the address inline. See [Setting Delivery and Billing Addresses](https://developers.booqable.com/v4.html#orders-setting-delivery-and-billing-addresses) for detailed examples. 
`delivery_address_property_id` | **uuid** <br>The UUID of the address [Property](https://developers.booqable.com/v4.html#properties) to use as the delivery address. Required when `fulfillment_type` is `delivery`. The property must be of type `address` and should belong either to the order or to the customer.<br>See [Setting Delivery and Billing Addresses](https://developers.booqable.com/v4.html#orders-setting-delivery-and-billing-addresses) for details on how to set addresses. 
`deposit_held_in_cents` | **integer** `readonly`<br>Amount of deposit held. 
`deposit_in_cents` | **integer** `readonly`<br>Deposit. 
`deposit_paid_in_cents` | **integer** `readonly`<br>How much of the deposit is paid. 
`deposit_refunded_in_cents` | **integer** `readonly`<br>How much of the deposit is refunded. 
`deposit_to_be_paid_in_cents` | **integer** `readonly`<br>The portion of the deposit that still needs to be paid. 
`deposit_to_refund_in_cents` | **integer** `readonly`<br>Amount of deposit (still) to be refunded. 
`deposit_type` | **enum** `nullable`<br>How deposit is calculated.<br> One of: `none`, `percentage_total`, `percentage`, `fixed`.
`deposit_value` | **float** <br>The value to use for `deposit_type`. 
`discount_in_cents` | **integer** `readonly`<br>Discount (incl. or excl. taxes based on `tax_strategy`). 
`discount_percentage` | **float** `readonly`<br>The discount percentage applied to this order. May update if order amount changes and type is `fixed`. 
`discount_type` | **enum** <br>Type of discount.<br> One of: `percentage`, `fixed`.
`discount_value` | **float** `writeonly`<br>The value to use for `discount_type`. 
`dismiss_coupon_errors` | **boolean** `writeonly`<br>When set to `true`, dismisses the coupon error warnings on the order and clears the stored coupon errors. 
`entirely_started` | **boolean** `readonly`<br>Whether all items on the order are started. 
`entirely_stopped` | **boolean** `readonly`<br>Whether all items on the order are stopped. 
`fulfillment_type` | **enum** <br>Indicates the process used to fulfill this order. Values can be `pickup` (customer collects items from a location) or `delivery` (items are delivered to the customer's address). This affects which address fields are required and whether delivery charges apply.<br> One of: `pickup`, `delivery`.
`grand_total_in_cents` | **integer** `readonly`<br>Total excl. taxes (excl. deposit). 
`grand_total_with_tax_in_cents` | **integer** `readonly`<br>Amount incl. taxes (excl. deposit). 
`has_signed_contract` | **boolean** `readonly`<br>Whether the order has a signed contract. 
`id` | **uuid** `readonly`<br>Primary key.
`item_count` | **integer** `readonly`<br>The number of items on the order. 
`location_shortage` | **boolean** `readonly`<br>Whether there is a shortage on the pickup location. This is `true` when the requested items are not available at the specific `start_location` selected for the order. 
`number` | **integer** `readonly`<br>The unique order number. 
`order_delivery_rate_attributes` | **hash** `writeonly`<br>Assign this attribute to create/update the order delivery rate as subresource of order in a single request. 
`order_delivery_rate_id` | **uuid** `nullable`<br>The id of the order delivery rate. 
`override_period_restrictions` | **boolean** <br>Force free period selection when there are restrictions enabled for the order period picker. 
`paid_in_cents` | **integer** `readonly`<br>How much was paid. 
`payment_status` | **enum** `readonly`<br>Indicates next step to take with respect to payment for this order. Values include `paid` (fully paid), `partially_paid` (some payments made), `overpaid` (more paid than required), `payment_due` (balance still due), or `process_deposit` (deposit needs processing).<br> One of: `paid`, `partially_paid`, `overpaid`, `payment_due`, `process_deposit`.
`price_in_cents` | **integer** `readonly`<br>Subtotal excl. taxes (excl. deposit). 
`properties` | **hash** `readonly`<br>A hash containing all property identifiers and values (include the properties relation if you need more detailed information). Properties of orders can be updated in bulk by writing to the `properties_attributes` attribute. 
`properties_attributes` | **array** `writeonly`<br>Create or update [Properties](https://developers.booqable.com/v4.html#properties) as part of the order in a single request. This is useful for setting custom fields and addresses inline without creating separate property resources first.<br>To set a delivery or billing address, include a property with `identifier` set to `delivery_address` or `billing_address` and provide the address fields (`address1`, `city`, `zipcode`, `country`, etc.). The order will automatically link to this address via `delivery_address_property_id` or `billing_address_property_id`.<br>See [Setting Delivery and Billing Addresses](https://developers.booqable.com/v4.html#orders-setting-delivery-and-billing-addresses) for complete examples and [Properties](https://developers.booqable.com/v4.html#properties) for all available address fields. 
`shortage` | **boolean** `readonly`<br>**Deprecated.** Duplicates `location_shortage` and is being phased out. Use `location_shortage` instead.<br>Whether there is a shortage for this order. This indicates that the requested quantity of one or more items cannot be fulfilled during the specified rental period. 
`start_location_id` | **uuid** <br>The [Location](https://developers.booqable.com/v4.html#locations) where the customer will pick up the items. 
`starts_at` | **datetime** `nullable`<br>When the items on the order become unavailable. This is the date/time when the rental period officially begins. Changing this date may result in shortages if the items are no longer available for the new time period.<br>Date and time at the company's location, with no time zone conversion applied. See [Rental Period and Time Zones](https://developers.booqable.com/v4.html#orders-rental-period-and-time-zones). 
`status` | **enum** `readonly-after-create`<br>Simplified status of the order. An order can be in a mixed state (i.e. partially started or stopped).<br>The `statuses` attribute contains the full list of current statuses, and `status_counts` specifies how many items are in each state.<br>This attribute can only be written when creating an order. Accepted statuses are `new`, `draft` and `reserved`.<br> One of: `new`, `draft`, `reserved`, `started`, `stopped`, `archived`, `canceled`.
`status_counts` | **hash** `readonly`<br>An object containing the status counts of planned products, like `{ "draft": 0, "reserved": 2, "started": 5, "stopped": 10 }`. 
`statuses` | **array[string]** `readonly`<br>Status(es) of planned products. 
`stop_location_id` | **uuid** <br>The [Location](https://developers.booqable.com/v4.html#locations) where the customer will return the items. 
`stops_at` | **datetime** `nullable`<br>When the items on the order become available again. This is the date/time when the rental period officially ends, and inventory becomes available for other orders after this point. Extending this date may result in shortages if the items are already booked for other orders.<br>Date and time at the company's location, with no time zone conversion applied. See [Rental Period and Time Zones](https://developers.booqable.com/v4.html#orders-rental-period-and-time-zones). 
`tag_list` | **array[string]** <br>Case insensitive tag list. 
`tax_in_cents` | **integer** `readonly`<br>Total tax. 
`tax_region_id` | **uuid** `nullable`<br>[TaxRegion](https://developers.booqable.com/v4.html#tax-regions) applied to this Order. 
`to_be_paid_in_cents` | **integer** `readonly`<br>Amount that (still) has to be paid. 
`total_discount_in_cents` | **integer** `readonly`<br>Total discount (incl. or excl. taxes based on `tax_strategy`). 
`total_in_cents` | **integer** `readonly`<br>The total order amount including rental amount, taxes, and deposit. 
`total_paid_in_cents` | **integer** `readonly`<br>The total amount that has been paid for this order. 
`total_to_be_paid_in_cents` | **integer** `readonly`<br>The total amount remaining to be paid for this order. 
`updated_at` | **datetime** `readonly`<br>When the resource was last updated.


## List orders


> How to fetch a list of orders:

```shell
  curl --get 'https://example.booqable.com/api/4/orders'
       --header 'content-type: application/json'
```

> A 200 status response looks like this:

```json
  {
    "data": [
      {
        "id": "3475c076-354c-4870-8326-459b23381f95",
        "type": "orders",
        "attributes": {
          "created_at": "2015-02-09T00:29:01.000000+00:00",
          "updated_at": "2015-02-09T00:29:01.000000+00:00",
          "number": 1,
          "status": "reserved",
          "statuses": [
            "reserved"
          ],
          "status_counts": {
            "draft": 0,
            "new": 0,
            "reserved": 1,
            "started": 0,
            "stopped": 0
          },
          "starts_at": "1968-05-13T20:54:01.000000+00:00",
          "stops_at": "1968-06-12T20:54:01.000000+00:00",
          "deposit_type": "percentage",
          "deposit_value": 10.0,
          "entirely_started": false,
          "entirely_stopped": false,
          "location_shortage": false,
          "shortage": false,
          "payment_status": "payment_due",
          "override_period_restrictions": false,
          "has_signed_contract": false,
          "item_count": 1,
          "tag_list": [
            "webshop"
          ],
          "properties": {
            "delivery_address": null,
            "billing_address": null
          },
          "amount_in_cents": 87392,
          "amount_paid_in_cents": 0,
          "amount_to_be_paid_in_cents": 87392,
          "deposit_in_cents": 10000,
          "deposit_held_in_cents": 0,
          "deposit_paid_in_cents": 0,
          "deposit_to_be_paid_in_cents": 10000,
          "deposit_refunded_in_cents": 0,
          "deposit_to_refund_in_cents": 0,
          "total_in_cents": 97392,
          "total_paid_in_cents": 0,
          "total_to_be_paid_in_cents": 97392,
          "total_discount_in_cents": 8025,
          "coupon_discount_in_cents": 0,
          "discount_in_cents": 8025,
          "grand_total_in_cents": 72225,
          "grand_total_with_tax_in_cents": 87392,
          "paid_in_cents": 0,
          "price_in_cents": 80250,
          "tax_in_cents": 15167,
          "to_be_paid_in_cents": 97392,
          "discount_type": "percentage",
          "discount_percentage": 10.0,
          "billing_address_property_id": null,
          "delivery_address_property_id": null,
          "fulfillment_type": "pickup",
          "delivery_address": null,
          "coupon_errors": null,
          "customer_id": "5e7fb1d5-a69a-4dad-8f6c-0a321ec6da2c",
          "tax_region_id": null,
          "coupon_id": null,
          "start_location_id": "595f65d5-8218-4704-83ae-39aff6d1aeb4",
          "stop_location_id": "595f65d5-8218-4704-83ae-39aff6d1aeb4",
          "order_delivery_rate_id": null
        },
        "relationships": {}
      }
    ],
    "meta": {}
  }
```

> How to filter orders by status:

```shell
  curl --get 'https://example.booqable.com/api/4/orders'
       --header 'content-type: application/json'
       --data-urlencode 'fields[orders]=id,status'
       --data-urlencode 'filter[status][not_eq]=canceled'
```

> A 200 status response looks like this:

```json
  {
    "data": [
      {
        "id": "80e68988-4d7a-4b50-8cc8-50513571e45f",
        "type": "orders",
        "attributes": {
          "status": "reserved"
        },
        "relationships": {}
      },
      {
        "id": "86d30e5b-2a69-4ac0-87c1-676ac1ae338f",
        "type": "orders",
        "attributes": {
          "status": "reserved"
        },
        "relationships": {}
      }
    ],
    "meta": {}
  }
```

### HTTP Request

`GET /api/4/orders`

### Request params

This request accepts the following parameters:

Name | Description
-- | --
`fields[]` | **array** <br>List of comma separated fields to include instead of the default fields. `?fields[orders]=created_at,updated_at,number`
`filter` | **hash** <br>The filters to apply `?filter[attribute][eq]=value`
`include` | **string** <br>List of comma seperated relationships to sideload. `?include=customer,coupon,start_location`
`meta` | **hash** <br>Metadata to send along. `?meta[total][]=count`
`page[number]` | **string** <br>The page to request.
`page[size]` | **string** <br>The amount of items per page.
`sort` | **string** <br>How to sort the data. `?sort=attribute1,-attribute2`


### Filters

This request can be filtered on:

Name | Description
-- | --
`amount_in_cents` | **integer** <br>`eq`, `not_eq`, `gt`, `gte`, `lt`, `lte`
`amount_paid_in_cents` | **integer** <br>`eq`, `not_eq`, `gt`, `gte`, `lt`, `lte`
`amount_to_be_paid_in_cents` | **integer** <br>`eq`, `not_eq`, `gt`, `gte`, `lt`, `lte`
`any_shortage` | **boolean** <br>`eq`
`billing_address_property_id` | **uuid** <br>`eq`, `not_eq`
`conditions` | **hash** <br>`eq`
`coupon_discount_in_cents` | **integer** <br>`eq`, `not_eq`, `gt`, `gte`, `lt`, `lte`
`coupon_id` | **uuid** <br>`eq`, `not_eq`
`created_at` | **datetime** <br>`eq`, `not_eq`, `gt`, `gte`, `lt`, `lte`
`customer_id` | **uuid** <br>`eq`, `not_eq`
`delivery_address_property_id` | **uuid** <br>`eq`, `not_eq`
`deposit_held_in_cents` | **integer** <br>`eq`, `not_eq`, `gt`, `gte`, `lt`, `lte`
`deposit_in_cents` | **integer** <br>`eq`, `not_eq`, `gt`, `gte`, `lt`, `lte`
`deposit_paid_in_cents` | **integer** <br>`eq`, `not_eq`, `gt`, `gte`, `lt`, `lte`
`deposit_refunded_in_cents` | **integer** <br>`eq`, `not_eq`, `gt`, `gte`, `lt`, `lte`
`deposit_to_be_paid_in_cents` | **integer** <br>`eq`, `not_eq`, `gt`, `gte`, `lt`, `lte`
`deposit_to_refund_in_cents` | **integer** <br>`eq`, `not_eq`, `gt`, `gte`, `lt`, `lte`
`deposit_type` | **enum** <br>`eq`
`discount_in_cents` | **integer** <br>`eq`, `not_eq`, `gt`, `gte`, `lt`, `lte`
`discount_percentage` | **float** <br>`eq`, `not_eq`, `gt`, `gte`, `lt`, `lte`
`discount_type` | **enum** <br>`eq`
`discount_value` | **float** <br>`eq`, `not_eq`, `gt`, `gte`, `lt`, `lte`
`fulfillment_type` | **string** <br>`eq`
`grand_total_in_cents` | **integer** <br>`eq`, `not_eq`, `gt`, `gte`, `lt`, `lte`
`grand_total_with_tax_in_cents` | **integer** <br>`eq`, `not_eq`, `gt`, `gte`, `lt`, `lte`
`has_signed_contract` | **boolean** <br>`eq`
`id` | **uuid** <br>`eq`, `not_eq`, `gt`
`item_count` | **integer** <br>`eq`, `not_eq`, `gt`, `gte`, `lt`, `lte`
`item_id` | **uuid** <br>`eq`
`location_shortage` | **boolean** <br>`eq`
`number` | **integer** <br>`eq`, `not_eq`, `gt`, `gte`, `lt`, `lte`
`order_delivery_rate_id` | **uuid** <br>`eq`, `not_eq`
`paid_in_cents` | **integer** <br>`eq`, `not_eq`, `gt`, `gte`, `lt`, `lte`
`payment_status` | **enum** <br>`eq`
`price_in_cents` | **integer** <br>`eq`, `not_eq`, `gt`, `gte`, `lt`, `lte`
`q` | **string** <br>`eq`
`shortage` | **boolean** <br>`eq`
`start_location_id` | **uuid** <br>`eq`, `not_eq`
`start_or_stop_time` | **datetime** <br>`eq`, `not_eq`, `gt`, `gte`, `lt`, `lte`, `between`
`starts_at` | **datetime** <br>`eq`, `not_eq`, `gt`, `gte`, `lt`, `lte`
`status` | **enum** <br>`eq`, `not_eq`
`statuses` | **array** <br>`eq`, `not_eq`
`stock_item_id` | **uuid** <br>`eq`
`stop_location_id` | **uuid** <br>`eq`, `not_eq`
`stops_at` | **datetime** <br>`eq`, `not_eq`, `gt`, `gte`, `lt`, `lte`
`tag_list` | **string** <br>`eq`
`tax_in_cents` | **integer** <br>`eq`, `not_eq`, `gt`, `gte`, `lt`, `lte`
`tax_region_id` | **uuid** <br>`eq`, `not_eq`
`to_be_paid_in_cents` | **integer** <br>`eq`, `not_eq`, `gt`, `gte`, `lt`, `lte`
`total_discount_in_cents` | **integer** <br>`eq`, `not_eq`, `gt`, `gte`, `lt`, `lte`
`total_in_cents` | **integer** <br>`eq`, `not_eq`, `gt`, `gte`, `lt`, `lte`
`total_paid_in_cents` | **integer** <br>`eq`, `not_eq`, `gt`, `gte`, `lt`, `lte`
`total_to_be_paid_in_cents` | **integer** <br>`eq`, `not_eq`, `gt`, `gte`, `lt`, `lte`
`updated_at` | **datetime** <br>`eq`, `not_eq`, `gt`, `gte`, `lt`, `lte`


### Meta

Results can be aggregated on:

Name | Description
-- | --
`amount_in_cents` | **array** <br>`sum`, `maximum`, `minimum`, `average`
`amount_paid_in_cents` | **array** <br>`sum`, `maximum`, `minimum`, `average`
`amount_to_be_paid_in_cents` | **array** <br>`sum`, `maximum`, `minimum`, `average`
`coupon_discount_in_cents` | **array** <br>`sum`, `maximum`, `minimum`, `average`
`deposit_held_in_cents` | **array** <br>`sum`, `maximum`, `minimum`, `average`
`deposit_in_cents` | **array** <br>`sum`, `maximum`, `minimum`, `average`
`deposit_paid_in_cents` | **array** <br>`sum`, `maximum`, `minimum`, `average`
`deposit_refunded_in_cents` | **array** <br>`sum`, `maximum`, `minimum`, `average`
`deposit_to_be_paid_in_cents` | **array** <br>`sum`, `maximum`, `minimum`, `average`
`deposit_to_refund_in_cents` | **array** <br>`sum`, `maximum`, `minimum`, `average`
`deposit_type` | **array** <br>`count`
`discount_in_cents` | **array** <br>`sum`, `maximum`, `minimum`, `average`
`discount_percentage` | **array** <br>`maximum`, `minimum`, `average`
`fulfillment_type` | **array** <br>`count`
`grand_total_in_cents` | **array** <br>`sum`, `maximum`, `minimum`, `average`
`grand_total_with_tax_in_cents` | **array** <br>`sum`, `maximum`, `minimum`, `average`
`item_count` | **array** <br>`sum`, `maximum`, `minimum`, `average`
`location_shortage` | **array** <br>`count`
`paid_in_cents` | **array** <br>`sum`, `maximum`, `minimum`, `average`
`payment_status` | **array** <br>`count`
`price_in_cents` | **array** <br>`sum`, `maximum`, `minimum`, `average`
`shortage` | **array** <br>`count`
`status` | **array** <br>`count`
`statuses` | **array** <br>`count`
`tag_list` | **array** <br>`count`
`tax_in_cents` | **array** <br>`sum`, `maximum`, `minimum`, `average`
`to_be_paid_in_cents` | **array** <br>`sum`, `maximum`, `minimum`, `average`
`total` | **array** <br>`count`
`total_discount_in_cents` | **array** <br>`sum`, `maximum`, `minimum`, `average`
`total_in_cents` | **array** <br>`sum`, `maximum`, `minimum`, `average`
`total_paid_in_cents` | **array** <br>`sum`, `maximum`, `minimum`, `average`
`total_to_be_paid_in_cents` | **array** <br>`sum`, `maximum`, `minimum`, `average`


### Includes

This request accepts the following includes:

<ul>
  <li><code>coupon</code></li>
  <li><code>customer</code></li>
  <li><code>properties</code></li>
  <li><code>start_location</code></li>
  <li><code>stop_location</code></li>
</ul>


## Search orders

Use advanced search to make logical filter groups with and/or operators.

> How to search for orders:

```shell
  curl --request POST
       --url 'https://example.booqable.com/api/4/orders/search'
       --header 'content-type: application/json'
       --data '{
         "fields": {
           "orders": "id"
         },
         "filter": {
           "conditions": {
             "operator": "and",
             "attributes": [
               {
                 "operator": "or",
                 "attributes": [
                   {
                     "starts_at": {
                       "gte": "2026-12-29T15:35:56Z",
                       "lte": "2027-01-01T15:35:56Z"
                     }
                   },
                   {
                     "stops_at": {
                       "gte": "2026-12-29T15:35:56Z",
                       "lte": "2027-01-01T15:35:56Z"
                     }
                   }
                 ]
               },
               {
                 "operator": "and",
                 "attributes": [
                   {
                     "deposit_type": "none"
                   },
                   {
                     "payment_status": "paid"
                   }
                 ]
               }
             ]
           }
         }
       }'
```

> A 200 status response looks like this:

```json
  {
    "data": [
      {
        "id": "b16cd617-07ab-4ca4-87d3-8868952b190e"
      },
      {
        "id": "6021cb4f-601d-47a1-8f99-610793da2ba1"
      }
    ]
  }
```

### HTTP Request

`POST /api/4/orders/search`

### Request params

This request accepts the following parameters:

Name | Description
-- | --
`fields[]` | **array** <br>List of comma separated fields to include instead of the default fields. `?fields[orders]=created_at,updated_at,number`
`filter` | **hash** <br>The filters to apply `?filter[attribute][eq]=value`
`include` | **string** <br>List of comma seperated relationships to sideload. `?include=customer,coupon,start_location`
`meta` | **hash** <br>Metadata to send along. `?meta[total][]=count`
`page[number]` | **string** <br>The page to request.
`page[size]` | **string** <br>The amount of items per page.
`sort` | **string** <br>How to sort the data. `?sort=attribute1,-attribute2`


### Filters

This request can be filtered on:

Name | Description
-- | --
`amount_in_cents` | **integer** <br>`eq`, `not_eq`, `gt`, `gte`, `lt`, `lte`
`amount_paid_in_cents` | **integer** <br>`eq`, `not_eq`, `gt`, `gte`, `lt`, `lte`
`amount_to_be_paid_in_cents` | **integer** <br>`eq`, `not_eq`, `gt`, `gte`, `lt`, `lte`
`any_shortage` | **boolean** <br>`eq`
`billing_address_property_id` | **uuid** <br>`eq`, `not_eq`
`conditions` | **hash** <br>`eq`
`coupon_discount_in_cents` | **integer** <br>`eq`, `not_eq`, `gt`, `gte`, `lt`, `lte`
`coupon_id` | **uuid** <br>`eq`, `not_eq`
`created_at` | **datetime** <br>`eq`, `not_eq`, `gt`, `gte`, `lt`, `lte`
`customer_id` | **uuid** <br>`eq`, `not_eq`
`delivery_address_property_id` | **uuid** <br>`eq`, `not_eq`
`deposit_held_in_cents` | **integer** <br>`eq`, `not_eq`, `gt`, `gte`, `lt`, `lte`
`deposit_in_cents` | **integer** <br>`eq`, `not_eq`, `gt`, `gte`, `lt`, `lte`
`deposit_paid_in_cents` | **integer** <br>`eq`, `not_eq`, `gt`, `gte`, `lt`, `lte`
`deposit_refunded_in_cents` | **integer** <br>`eq`, `not_eq`, `gt`, `gte`, `lt`, `lte`
`deposit_to_be_paid_in_cents` | **integer** <br>`eq`, `not_eq`, `gt`, `gte`, `lt`, `lte`
`deposit_to_refund_in_cents` | **integer** <br>`eq`, `not_eq`, `gt`, `gte`, `lt`, `lte`
`deposit_type` | **enum** <br>`eq`
`discount_in_cents` | **integer** <br>`eq`, `not_eq`, `gt`, `gte`, `lt`, `lte`
`discount_percentage` | **float** <br>`eq`, `not_eq`, `gt`, `gte`, `lt`, `lte`
`discount_type` | **enum** <br>`eq`
`discount_value` | **float** <br>`eq`, `not_eq`, `gt`, `gte`, `lt`, `lte`
`fulfillment_type` | **string** <br>`eq`
`grand_total_in_cents` | **integer** <br>`eq`, `not_eq`, `gt`, `gte`, `lt`, `lte`
`grand_total_with_tax_in_cents` | **integer** <br>`eq`, `not_eq`, `gt`, `gte`, `lt`, `lte`
`has_signed_contract` | **boolean** <br>`eq`
`id` | **uuid** <br>`eq`, `not_eq`, `gt`
`item_count` | **integer** <br>`eq`, `not_eq`, `gt`, `gte`, `lt`, `lte`
`item_id` | **uuid** <br>`eq`
`location_shortage` | **boolean** <br>`eq`
`number` | **integer** <br>`eq`, `not_eq`, `gt`, `gte`, `lt`, `lte`
`order_delivery_rate_id` | **uuid** <br>`eq`, `not_eq`
`paid_in_cents` | **integer** <br>`eq`, `not_eq`, `gt`, `gte`, `lt`, `lte`
`payment_status` | **enum** <br>`eq`
`price_in_cents` | **integer** <br>`eq`, `not_eq`, `gt`, `gte`, `lt`, `lte`
`q` | **string** <br>`eq`
`shortage` | **boolean** <br>`eq`
`start_location_id` | **uuid** <br>`eq`, `not_eq`
`start_or_stop_time` | **datetime** <br>`eq`, `not_eq`, `gt`, `gte`, `lt`, `lte`, `between`
`starts_at` | **datetime** <br>`eq`, `not_eq`, `gt`, `gte`, `lt`, `lte`
`status` | **enum** <br>`eq`, `not_eq`
`statuses` | **array** <br>`eq`, `not_eq`
`stock_item_id` | **uuid** <br>`eq`
`stop_location_id` | **uuid** <br>`eq`, `not_eq`
`stops_at` | **datetime** <br>`eq`, `not_eq`, `gt`, `gte`, `lt`, `lte`
`tag_list` | **string** <br>`eq`
`tax_in_cents` | **integer** <br>`eq`, `not_eq`, `gt`, `gte`, `lt`, `lte`
`tax_region_id` | **uuid** <br>`eq`, `not_eq`
`to_be_paid_in_cents` | **integer** <br>`eq`, `not_eq`, `gt`, `gte`, `lt`, `lte`
`total_discount_in_cents` | **integer** <br>`eq`, `not_eq`, `gt`, `gte`, `lt`, `lte`
`total_in_cents` | **integer** <br>`eq`, `not_eq`, `gt`, `gte`, `lt`, `lte`
`total_paid_in_cents` | **integer** <br>`eq`, `not_eq`, `gt`, `gte`, `lt`, `lte`
`total_to_be_paid_in_cents` | **integer** <br>`eq`, `not_eq`, `gt`, `gte`, `lt`, `lte`
`updated_at` | **datetime** <br>`eq`, `not_eq`, `gt`, `gte`, `lt`, `lte`


### Meta

Results can be aggregated on:

Name | Description
-- | --
`amount_in_cents` | **array** <br>`sum`, `maximum`, `minimum`, `average`
`amount_paid_in_cents` | **array** <br>`sum`, `maximum`, `minimum`, `average`
`amount_to_be_paid_in_cents` | **array** <br>`sum`, `maximum`, `minimum`, `average`
`coupon_discount_in_cents` | **array** <br>`sum`, `maximum`, `minimum`, `average`
`deposit_held_in_cents` | **array** <br>`sum`, `maximum`, `minimum`, `average`
`deposit_in_cents` | **array** <br>`sum`, `maximum`, `minimum`, `average`
`deposit_paid_in_cents` | **array** <br>`sum`, `maximum`, `minimum`, `average`
`deposit_refunded_in_cents` | **array** <br>`sum`, `maximum`, `minimum`, `average`
`deposit_to_be_paid_in_cents` | **array** <br>`sum`, `maximum`, `minimum`, `average`
`deposit_to_refund_in_cents` | **array** <br>`sum`, `maximum`, `minimum`, `average`
`deposit_type` | **array** <br>`count`
`discount_in_cents` | **array** <br>`sum`, `maximum`, `minimum`, `average`
`discount_percentage` | **array** <br>`maximum`, `minimum`, `average`
`fulfillment_type` | **array** <br>`count`
`grand_total_in_cents` | **array** <br>`sum`, `maximum`, `minimum`, `average`
`grand_total_with_tax_in_cents` | **array** <br>`sum`, `maximum`, `minimum`, `average`
`item_count` | **array** <br>`sum`, `maximum`, `minimum`, `average`
`location_shortage` | **array** <br>`count`
`paid_in_cents` | **array** <br>`sum`, `maximum`, `minimum`, `average`
`payment_status` | **array** <br>`count`
`price_in_cents` | **array** <br>`sum`, `maximum`, `minimum`, `average`
`shortage` | **array** <br>`count`
`status` | **array** <br>`count`
`statuses` | **array** <br>`count`
`tag_list` | **array** <br>`count`
`tax_in_cents` | **array** <br>`sum`, `maximum`, `minimum`, `average`
`to_be_paid_in_cents` | **array** <br>`sum`, `maximum`, `minimum`, `average`
`total` | **array** <br>`count`
`total_discount_in_cents` | **array** <br>`sum`, `maximum`, `minimum`, `average`
`total_in_cents` | **array** <br>`sum`, `maximum`, `minimum`, `average`
`total_paid_in_cents` | **array** <br>`sum`, `maximum`, `minimum`, `average`
`total_to_be_paid_in_cents` | **array** <br>`sum`, `maximum`, `minimum`, `average`


### Includes

This request accepts the following includes:

<ul>
  <li><code>coupon</code></li>
  <li><code>customer</code></li>
  <li><code>properties</code></li>
  <li><code>start_location</code></li>
  <li><code>stop_location</code></li>
</ul>


## New order

Returns an existing or new order for the current employee.

> How to fetch a new order:

```shell
  curl --get 'https://example.booqable.com/api/4/orders/new'
       --header 'content-type: application/json'
```

> A 200 status response looks like this:

```json
  {
    "data": {
      "id": "952676bb-b830-4efa-8bd4-6b03b23fbe32",
      "type": "orders",
      "attributes": {
        "created_at": "2025-08-08T10:38:00.000000+00:00",
        "updated_at": "2025-08-08T10:38:00.000000+00:00",
        "number": null,
        "status": "new",
        "statuses": [
          "new"
        ],
        "status_counts": {
          "new": 0,
          "draft": 0,
          "reserved": 0,
          "started": 0,
          "stopped": 0
        },
        "starts_at": null,
        "stops_at": null,
        "deposit_type": "percentage",
        "deposit_value": 100.0,
        "entirely_started": true,
        "entirely_stopped": false,
        "location_shortage": false,
        "shortage": false,
        "payment_status": "paid",
        "override_period_restrictions": false,
        "has_signed_contract": false,
        "item_count": 0,
        "tag_list": [],
        "properties": {
          "delivery_address": null,
          "billing_address": null
        },
        "amount_in_cents": 0,
        "amount_paid_in_cents": 0,
        "amount_to_be_paid_in_cents": null,
        "deposit_in_cents": 0,
        "deposit_held_in_cents": 0,
        "deposit_paid_in_cents": 0,
        "deposit_to_be_paid_in_cents": null,
        "deposit_refunded_in_cents": 0,
        "deposit_to_refund_in_cents": 0,
        "total_in_cents": 0,
        "total_paid_in_cents": 0,
        "total_to_be_paid_in_cents": 0,
        "total_discount_in_cents": 0,
        "coupon_discount_in_cents": 0,
        "discount_in_cents": 0,
        "grand_total_in_cents": 0,
        "grand_total_with_tax_in_cents": 0,
        "paid_in_cents": 0,
        "price_in_cents": 0,
        "tax_in_cents": 0,
        "to_be_paid_in_cents": 0,
        "discount_type": "percentage",
        "discount_percentage": 0.0,
        "billing_address_property_id": null,
        "delivery_address_property_id": null,
        "fulfillment_type": "pickup",
        "delivery_address": null,
        "coupon_errors": null,
        "customer_id": null,
        "tax_region_id": null,
        "coupon_id": null,
        "start_location_id": "a1af9993-17e0-4410-8fd6-a096f9bcdd0d",
        "stop_location_id": "a1af9993-17e0-4410-8fd6-a096f9bcdd0d",
        "order_delivery_rate_id": null
      },
      "relationships": {}
    },
    "meta": {}
  }
```

### HTTP Request

`GET /api/4/orders/new`

### Request params

This request accepts the following parameters:

Name | Description
-- | --
`fields[]` | **array** <br>List of comma separated fields to include instead of the default fields. `?fields[orders]=created_at,updated_at,number`
`include` | **string** <br>List of comma seperated relationships to sideload. `?include=barcode,coupon,customer`


### Includes

This request accepts the following includes:

<ul>
  <li><code>barcode</code></li>
  <li><code>coupon</code></li>
  <li>
    <code>customer</code>
    <ul>
      <li><code>merge_suggestion_customer</code></li>
      <li><code>payment_methods</code></li>
      <li><code>properties</code></li>
    </ul>
  </li>
  <li><code>documents</code></li>
  <li>
    <code>lines</code>
    <ul>
      <li>
          <code>item</code>
          <ul>
            <li><code>barcode</code></li>
            <li><code>bundle_items</code></li>
            <li><code>photo</code></li>
            <li><code>properties</code></li>
          </ul>
      </li>
      <li>
          <code>planning</code>
          <ul>
            <li>
                  <code>stock_item_plannings</code>
                  <ul>
                    <li>
                            <code>stock_item</code>
                            <ul>
                              <li><code>barcode</code></li>
                            </ul>
                    </li>
                  </ul>
            </li>
          </ul>
      </li>
      <li><code>tax_category</code></li>
    </ul>
  </li>
  <li><code>notes</code></li>
  <li><code>order_delivery_rate</code></li>
  <li>
    <code>payments</code>
    <ul>
      <li><code>payment_method</code></li>
    </ul>
  </li>
  <li><code>properties</code></li>
  <li><code>start_location</code></li>
  <li><code>stop_location</code></li>
  <li><code>tax_region</code></li>
  <li><code>tax_values</code></li>
</ul>


## Fetch an order


> How to fetch an order:

```shell
  curl --get 'https://example.booqable.com/api/4/orders/620766b9-d5c5-4e8d-83cd-c106f1bb148e'
       --header 'content-type: application/json'
```

> A 200 status response looks like this:

```json
  {
    "data": {
      "id": "620766b9-d5c5-4e8d-83cd-c106f1bb148e",
      "type": "orders",
      "attributes": {
        "created_at": "2015-07-07T09:48:01.000000+00:00",
        "updated_at": "2015-07-07T09:48:01.000000+00:00",
        "number": 1,
        "status": "reserved",
        "statuses": [
          "reserved"
        ],
        "status_counts": {
          "draft": 0,
          "new": 0,
          "reserved": 1,
          "started": 0,
          "stopped": 0
        },
        "starts_at": "1968-10-09T06:13:01.000000+00:00",
        "stops_at": "1968-11-08T06:13:01.000000+00:00",
        "deposit_type": "percentage",
        "deposit_value": 10.0,
        "entirely_started": false,
        "entirely_stopped": false,
        "location_shortage": false,
        "shortage": false,
        "payment_status": "payment_due",
        "override_period_restrictions": false,
        "has_signed_contract": false,
        "item_count": 1,
        "tag_list": [
          "webshop"
        ],
        "properties": {
          "delivery_address": null,
          "billing_address": null
        },
        "amount_in_cents": 87392,
        "amount_paid_in_cents": 0,
        "amount_to_be_paid_in_cents": 87392,
        "deposit_in_cents": 10000,
        "deposit_held_in_cents": 0,
        "deposit_paid_in_cents": 0,
        "deposit_to_be_paid_in_cents": 10000,
        "deposit_refunded_in_cents": 0,
        "deposit_to_refund_in_cents": 0,
        "total_in_cents": 97392,
        "total_paid_in_cents": 0,
        "total_to_be_paid_in_cents": 97392,
        "total_discount_in_cents": 8025,
        "coupon_discount_in_cents": 0,
        "discount_in_cents": 8025,
        "grand_total_in_cents": 72225,
        "grand_total_with_tax_in_cents": 87392,
        "paid_in_cents": 0,
        "price_in_cents": 80250,
        "tax_in_cents": 15167,
        "to_be_paid_in_cents": 97392,
        "discount_type": "percentage",
        "discount_percentage": 10.0,
        "billing_address_property_id": null,
        "delivery_address_property_id": null,
        "fulfillment_type": "pickup",
        "delivery_address": null,
        "coupon_errors": null,
        "customer_id": "af4ff106-fdde-49e2-83ec-57302f00cd68",
        "tax_region_id": null,
        "coupon_id": null,
        "start_location_id": "8a045d6d-cb6a-4ead-8c79-6e7bc659d7d4",
        "stop_location_id": "8a045d6d-cb6a-4ead-8c79-6e7bc659d7d4",
        "order_delivery_rate_id": null
      },
      "relationships": {}
    },
    "meta": {}
  }
```

### HTTP Request

`GET /api/4/orders/{id}`

### Request params

This request accepts the following parameters:

Name | Description
-- | --
`fields[]` | **array** <br>List of comma separated fields to include instead of the default fields. `?fields[orders]=created_at,updated_at,number`
`include` | **string** <br>List of comma seperated relationships to sideload. `?include=barcode,coupon,customer`


### Includes

This request accepts the following includes:

<ul>
  <li><code>barcode</code></li>
  <li><code>coupon</code></li>
  <li>
    <code>customer</code>
    <ul>
      <li><code>merge_suggestion_customer</code></li>
      <li><code>payment_methods</code></li>
      <li><code>properties</code></li>
    </ul>
  </li>
  <li><code>documents</code></li>
  <li>
    <code>lines</code>
    <ul>
      <li>
          <code>item</code>
          <ul>
            <li><code>barcode</code></li>
            <li><code>bundle_items</code></li>
            <li><code>photo</code></li>
            <li><code>properties</code></li>
          </ul>
      </li>
      <li>
          <code>planning</code>
          <ul>
            <li>
                  <code>stock_item_plannings</code>
                  <ul>
                    <li>
                            <code>stock_item</code>
                            <ul>
                              <li><code>barcode</code></li>
                            </ul>
                    </li>
                  </ul>
            </li>
          </ul>
      </li>
      <li><code>tax_category</code></li>
    </ul>
  </li>
  <li><code>notes</code></li>
  <li><code>order_delivery_rate</code></li>
  <li>
    <code>payments</code>
    <ul>
      <li><code>payment_method</code></li>
    </ul>
  </li>
  <li><code>properties</code></li>
  <li><code>start_location</code></li>
  <li><code>stop_location</code></li>
  <li><code>tax_region</code></li>
  <li><code>tax_values</code></li>
</ul>


## Create an order

When creating an order it is possible to choose the initial status. Accepted statuses
are `new`, `draft` and `reserved`.

The created Order is empty (contains no products or other lines). To book products,
stock items or bundles on an order, use the [OrderFulfillment](https://developers.booqable.com/v4.html#order-fulfillments) API.

<aside class="warning">
    The <code>draft</code> status used to be named <code>concept</code>.
    This value is no longer supported.
  </aside>

When the following attributes are not specified, a sensible default will be picked:

- `deposit_type` - From customer settings, or global default deposit type.
- `deposit_value` - From customer settings, or global default deposit type.
- `discount_type` - From customer settings.
- `tax_region_id` - From customer settings.
- `start_location_id` - First created active location.
- `stop_location_id` - First created active location.

> How to create an order:

```shell
  curl --request POST
       --url 'https://example.booqable.com/api/4/orders'
       --header 'content-type: application/json'
       --data '{
         "data": {
           "type": "orders",
           "attributes": {
             "starts_at": "2026-09-25T14:40:01.000000+00:00",
             "stops_at": "2026-11-03T14:40:01.000000+00:00"
           }
         }
       }'
```

> A 201 status response looks like this:

```json
  {
    "data": {
      "id": "2ad70f42-1f86-4a2a-80fd-d3da815fcc0a",
      "type": "orders",
      "attributes": {
        "created_at": "2026-09-22T14:40:01.000000+00:00",
        "updated_at": "2026-09-22T14:40:01.000000+00:00",
        "number": null,
        "status": "new",
        "statuses": [
          "new"
        ],
        "status_counts": {
          "new": 0,
          "draft": 0,
          "reserved": 0,
          "started": 0,
          "stopped": 0
        },
        "starts_at": "2026-09-25T14:40:01.000000+00:00",
        "stops_at": "2026-11-03T14:40:01.000000+00:00",
        "deposit_type": "percentage",
        "deposit_value": 100.0,
        "entirely_started": true,
        "entirely_stopped": false,
        "location_shortage": false,
        "shortage": false,
        "payment_status": "paid",
        "override_period_restrictions": false,
        "has_signed_contract": false,
        "item_count": 0,
        "tag_list": [],
        "properties": {
          "delivery_address": null,
          "billing_address": null
        },
        "amount_in_cents": 0,
        "amount_paid_in_cents": 0,
        "amount_to_be_paid_in_cents": null,
        "deposit_in_cents": 0,
        "deposit_held_in_cents": 0,
        "deposit_paid_in_cents": 0,
        "deposit_to_be_paid_in_cents": null,
        "deposit_refunded_in_cents": 0,
        "deposit_to_refund_in_cents": 0,
        "total_in_cents": 0,
        "total_paid_in_cents": 0,
        "total_to_be_paid_in_cents": 0,
        "total_discount_in_cents": 0,
        "coupon_discount_in_cents": 0,
        "discount_in_cents": 0,
        "grand_total_in_cents": 0,
        "grand_total_with_tax_in_cents": 0,
        "paid_in_cents": 0,
        "price_in_cents": 0,
        "tax_in_cents": 0,
        "to_be_paid_in_cents": 0,
        "discount_type": "percentage",
        "discount_percentage": 0.0,
        "billing_address_property_id": null,
        "delivery_address_property_id": null,
        "fulfillment_type": "pickup",
        "delivery_address": null,
        "coupon_errors": null,
        "customer_id": null,
        "tax_region_id": null,
        "coupon_id": null,
        "start_location_id": "e425fa84-11b4-48c8-8c41-73bdfabc34d9",
        "stop_location_id": "e425fa84-11b4-48c8-8c41-73bdfabc34d9",
        "order_delivery_rate_id": null
      },
      "relationships": {}
    },
    "meta": {}
  }
```

> Create an order with delivery address:

```shell
  curl --request POST
       --url 'https://example.booqable.com/api/4/orders'
       --header 'content-type: application/json'
       --data '{
         "data": {
           "type": "orders",
           "attributes": {
             "customer_id": "3a27640b-1429-4e99-8731-797893bb4e7a",
             "fulfillment_type": "delivery",
             "starts_at": "2018-04-05T18:58:00.000000+00:00",
             "stops_at": "2018-05-14T18:58:00.000000+00:00",
             "start_location_id": "46d00ab8-c063-4a54-8b94-db5d2eff88fe",
             "stop_location_id": "46d00ab8-c063-4a54-8b94-db5d2eff88fe",
             "properties_attributes": [
               {
                 "identifier": "delivery_address",
                 "name": "Delivery address",
                 "property_type": "address",
                 "address1": "81801 Overseas Hwy",
                 "address2": "Suite 100",
                 "city": "Islamorada",
                 "region": "Florida",
                 "zipcode": "33036",
                 "country": "United States"
               }
             ]
           }
         }
       }'
```

> A 201 status response looks like this:

```json
  {
    "data": {
      "id": "a627b12b-8d33-4094-8653-d80ec942410b",
      "type": "orders",
      "attributes": {
        "created_at": "2018-04-02T18:58:00.000000+00:00",
        "updated_at": "2018-04-02T18:58:00.000000+00:00",
        "number": null,
        "status": "new",
        "statuses": [
          "new"
        ],
        "status_counts": {
          "new": 0,
          "draft": 0,
          "reserved": 0,
          "started": 0,
          "stopped": 0
        },
        "starts_at": "2018-04-05T18:58:00.000000+00:00",
        "stops_at": "2018-05-14T18:58:00.000000+00:00",
        "deposit_type": "percentage",
        "deposit_value": 100.0,
        "entirely_started": true,
        "entirely_stopped": false,
        "location_shortage": false,
        "shortage": false,
        "payment_status": "paid",
        "override_period_restrictions": false,
        "has_signed_contract": false,
        "item_count": 0,
        "tag_list": [],
        "properties": {
          "delivery_address": "81801 Overseas Hwy\nSuite 100\nIslamorada Florida 33036\nUnited States",
          "billing_address": "81801 Overseas Hwy\nSuite 100\nIslamorada Florida 33036\nUnited States"
        },
        "amount_in_cents": 0,
        "amount_paid_in_cents": 0,
        "amount_to_be_paid_in_cents": null,
        "deposit_in_cents": 0,
        "deposit_held_in_cents": 0,
        "deposit_paid_in_cents": 0,
        "deposit_to_be_paid_in_cents": null,
        "deposit_refunded_in_cents": 0,
        "deposit_to_refund_in_cents": 0,
        "total_in_cents": 0,
        "total_paid_in_cents": 0,
        "total_to_be_paid_in_cents": 0,
        "total_discount_in_cents": 0,
        "coupon_discount_in_cents": 0,
        "discount_in_cents": 0,
        "grand_total_in_cents": 0,
        "grand_total_with_tax_in_cents": 0,
        "paid_in_cents": 0,
        "price_in_cents": 0,
        "tax_in_cents": 0,
        "to_be_paid_in_cents": 0,
        "discount_type": "percentage",
        "discount_percentage": 0.0,
        "billing_address_property_id": null,
        "delivery_address_property_id": "c145ac19-ea96-40c6-8d7c-9dc81eec5035",
        "fulfillment_type": "delivery",
        "delivery_address": "81801 Overseas Hwy\nSuite 100\nIslamorada Florida 33036\nUnited States",
        "coupon_errors": null,
        "customer_id": "3a27640b-1429-4e99-8731-797893bb4e7a",
        "tax_region_id": null,
        "coupon_id": null,
        "start_location_id": "46d00ab8-c063-4a54-8b94-db5d2eff88fe",
        "stop_location_id": "46d00ab8-c063-4a54-8b94-db5d2eff88fe",
        "order_delivery_rate_id": null
      },
      "relationships": {}
    },
    "meta": {}
  }
```

### HTTP Request

`POST /api/4/orders`

### Request params

This request accepts the following parameters:

Name | Description
-- | --
`fields[]` | **array** <br>List of comma separated fields to include instead of the default fields. `?fields[orders]=created_at,updated_at,number`
`include` | **string** <br>List of comma seperated relationships to sideload. `?include=barcode,coupon,customer`


### Request body

This request accepts the following body:

Name | Description
-- | --
`data[attributes][billing_address_property_id]` | **uuid** <br>The UUID of the address [Property](https://developers.booqable.com/v4.html#properties) to use as the billing address. The property must be of type `address` and should belong either to the order or to the customer.<br>See [Setting Delivery and Billing Addresses](https://developers.booqable.com/v4.html#orders-setting-delivery-and-billing-addresses) for details on how to set addresses. 
`data[attributes][confirm_shortage]` | **boolean** <br>When set to `true`, this confirms a shortage warning during an update operation. Use this parameter when you receive a shortage warning but want to proceed with the update despite the shortage. Overriding shortage is only possible when the affected [ProductGroup](https://developers.booqable.com/v4.html#product-groups) is configured to allow shortage. 
`data[attributes][coupon_id]` | **uuid** <br>The [Coupon](https://developers.booqable.com/v4.html#coupons) added to this Order. 
`data[attributes][customer_id]` | **uuid** <br>The [Customer](https://developers.booqable.com/v4.html#customers) this Order is for. 
`data[attributes][delivery_address]` | **string** <br>**Read-only.** A formatted string representation of the delivery address. This attribute cannot be written to directly.<br>To set the delivery address, use either `delivery_address_property_id` to reference an existing address [Property](https://developers.booqable.com/v4.html#properties), or use `properties_attributes` to create the address inline. See [Setting Delivery and Billing Addresses](https://developers.booqable.com/v4.html#orders-setting-delivery-and-billing-addresses) for detailed examples. 
`data[attributes][delivery_address_property_id]` | **uuid** <br>The UUID of the address [Property](https://developers.booqable.com/v4.html#properties) to use as the delivery address. Required when `fulfillment_type` is `delivery`. The property must be of type `address` and should belong either to the order or to the customer.<br>See [Setting Delivery and Billing Addresses](https://developers.booqable.com/v4.html#orders-setting-delivery-and-billing-addresses) for details on how to set addresses. 
`data[attributes][deposit_type]` | **enum** <br>How deposit is calculated.<br> One of: `none`, `percentage_total`, `percentage`, `fixed`.
`data[attributes][deposit_value]` | **float** <br>The value to use for `deposit_type`. 
`data[attributes][discount_type]` | **enum** <br>Type of discount.<br> One of: `percentage`, `fixed`.
`data[attributes][discount_value]` | **float** <br>The value to use for `discount_type`. 
`data[attributes][dismiss_coupon_errors]` | **boolean** <br>When set to `true`, dismisses the coupon error warnings on the order and clears the stored coupon errors. 
`data[attributes][fulfillment_type]` | **enum** <br>Indicates the process used to fulfill this order. Values can be `pickup` (customer collects items from a location) or `delivery` (items are delivered to the customer's address). This affects which address fields are required and whether delivery charges apply.<br> One of: `pickup`, `delivery`.
`data[attributes][order_delivery_rate_attributes]` | **hash** <br>Assign this attribute to create/update the order delivery rate as subresource of order in a single request. 
`data[attributes][order_delivery_rate_id]` | **uuid** <br>The id of the order delivery rate. 
`data[attributes][override_period_restrictions]` | **boolean** <br>Force free period selection when there are restrictions enabled for the order period picker. 
`data[attributes][properties_attributes][]` | **array** <br>Create or update [Properties](https://developers.booqable.com/v4.html#properties) as part of the order in a single request. This is useful for setting custom fields and addresses inline without creating separate property resources first.<br>To set a delivery or billing address, include a property with `identifier` set to `delivery_address` or `billing_address` and provide the address fields (`address1`, `city`, `zipcode`, `country`, etc.). The order will automatically link to this address via `delivery_address_property_id` or `billing_address_property_id`.<br>See [Setting Delivery and Billing Addresses](https://developers.booqable.com/v4.html#orders-setting-delivery-and-billing-addresses) for complete examples and [Properties](https://developers.booqable.com/v4.html#properties) for all available address fields. 
`data[attributes][start_location_id]` | **uuid** <br>The [Location](https://developers.booqable.com/v4.html#locations) where the customer will pick up the items. 
`data[attributes][starts_at]` | **datetime** <br>When the items on the order become unavailable. This is the date/time when the rental period officially begins. Changing this date may result in shortages if the items are no longer available for the new time period.<br>Date and time at the company's location, with no time zone conversion applied. See [Rental Period and Time Zones](https://developers.booqable.com/v4.html#orders-rental-period-and-time-zones). 
`data[attributes][status]` | **enum** <br>Simplified status of the order. An order can be in a mixed state (i.e. partially started or stopped).<br>The `statuses` attribute contains the full list of current statuses, and `status_counts` specifies how many items are in each state.<br>This attribute can only be written when creating an order. Accepted statuses are `new`, `draft` and `reserved`.<br> One of: `new`, `draft`, `reserved`, `started`, `stopped`, `archived`, `canceled`.
`data[attributes][stop_location_id]` | **uuid** <br>The [Location](https://developers.booqable.com/v4.html#locations) where the customer will return the items. 
`data[attributes][stops_at]` | **datetime** <br>When the items on the order become available again. This is the date/time when the rental period officially ends, and inventory becomes available for other orders after this point. Extending this date may result in shortages if the items are already booked for other orders.<br>Date and time at the company's location, with no time zone conversion applied. See [Rental Period and Time Zones](https://developers.booqable.com/v4.html#orders-rental-period-and-time-zones). 
`data[attributes][tag_list]` | **array[string]** <br>Case insensitive tag list. 
`data[attributes][tax_region_id]` | **uuid** <br>[TaxRegion](https://developers.booqable.com/v4.html#tax-regions) applied to this Order. 


### Includes

This request accepts the following includes:

<ul>
  <li><code>barcode</code></li>
  <li><code>coupon</code></li>
  <li>
    <code>customer</code>
    <ul>
      <li><code>merge_suggestion_customer</code></li>
      <li><code>payment_methods</code></li>
      <li><code>properties</code></li>
    </ul>
  </li>
  <li><code>documents</code></li>
  <li>
    <code>lines</code>
    <ul>
      <li>
          <code>item</code>
          <ul>
            <li><code>barcode</code></li>
            <li><code>bundle_items</code></li>
            <li><code>photo</code></li>
            <li><code>properties</code></li>
          </ul>
      </li>
      <li>
          <code>planning</code>
          <ul>
            <li>
                  <code>stock_item_plannings</code>
                  <ul>
                    <li>
                            <code>stock_item</code>
                            <ul>
                              <li><code>barcode</code></li>
                            </ul>
                    </li>
                  </ul>
            </li>
          </ul>
      </li>
      <li><code>tax_category</code></li>
    </ul>
  </li>
  <li><code>notes</code></li>
  <li><code>order_delivery_rate</code></li>
  <li>
    <code>payments</code>
    <ul>
      <li><code>payment_method</code></li>
    </ul>
  </li>
  <li><code>properties</code></li>
  <li><code>start_location</code></li>
  <li><code>stop_location</code></li>
  <li><code>tax_region</code></li>
  <li><code>tax_values</code></li>
</ul>


## Update an order

When updating a customer on an order the following settings will be applied and prices will be calculated accordingly:

- `discount_percentage`
- `deposit_type`
- `deposit_value`
- `tax_region_id`

> How to assign a (new) customer to an order:

```shell
  curl --request PUT
       --url 'https://example.booqable.com/api/4/orders/b7fc4715-4681-4fbf-8786-f911532c94f1'
       --header 'content-type: application/json'
       --data '{
         "fields": {
           "orders": "customer_id,tax_region_id,price_in_cents,grand_total_with_tax_in_cents,to_be_paid_in_cents"
         },
         "data": {
           "id": "b7fc4715-4681-4fbf-8786-f911532c94f1",
           "type": "orders",
           "attributes": {
             "customer_id": "62778da7-58fa-4717-8474-a9bcd8c003b4"
           }
         }
       }'
```

> A 200 status response looks like this:

```json
  {
    "data": {
      "id": "b7fc4715-4681-4fbf-8786-f911532c94f1",
      "type": "orders",
      "attributes": {
        "grand_total_with_tax_in_cents": 97102,
        "price_in_cents": 80250,
        "to_be_paid_in_cents": 197102,
        "customer_id": "62778da7-58fa-4717-8474-a9bcd8c003b4",
        "tax_region_id": null
      },
      "relationships": {}
    },
    "meta": {}
  }
```

> How to update the deposit_type:

```shell
  curl --request PUT
       --url 'https://example.booqable.com/api/4/orders/2508bac9-57f4-4320-8fe5-e3e30186754d'
       --header 'content-type: application/json'
       --data '{
         "fields": {
           "orders": "deposit_type,deposit_in_cents,to_be_paid_in_cents,deposit_paid_in_cents"
         },
         "data": {
           "id": "2508bac9-57f4-4320-8fe5-e3e30186754d",
           "type": "orders",
           "attributes": {
             "deposit_type": "percentage"
           }
         }
       }'
```

> A 200 status response looks like this:

```json
  {
    "data": {
      "id": "2508bac9-57f4-4320-8fe5-e3e30186754d",
      "type": "orders",
      "attributes": {
        "deposit_type": "percentage",
        "deposit_in_cents": 10000,
        "deposit_paid_in_cents": 0,
        "to_be_paid_in_cents": 97392
      },
      "relationships": {}
    },
    "meta": {}
  }
```

> Updating stops_at resulting in a shortage:

```shell
  curl --request PUT
       --url 'https://example.booqable.com/api/4/orders/93a4240b-dabb-4402-8f6c-bc85a87f922c'
       --header 'content-type: application/json'
       --data '{
         "data": {
           "id": "93a4240b-dabb-4402-8f6c-bc85a87f922c",
           "type": "orders",
           "attributes": {
             "stops_at": "2024-06-14T15:18:00.000000+00:00"
           }
         }
       }'
```

> A 422 status response looks like this:

```json
  {
    "errors": [
      {
        "code": "stock_item_specified",
        "status": "422",
        "title": "Stock item specified",
        "detail": "One or more items are not available",
        "meta": {
          "warning": [],
          "blocking": [
            {
              "reason": "stock_item_specified",
              "item_id": "6b8dcfd1-8b08-4c90-8a27-22ad5a6a3ae9",
              "unavailable": [
                "e58fe3d1-2652-4c3c-8432-caf5b7148a09"
              ],
              "available": [
                "05f42f25-5487-40b6-8494-463dcf974a53"
              ],
              "orders": [
                {
                  "id": "80677aa0-3465-46c7-85a0-c9aa2b4ab20c",
                  "stock_item_ids": [
                    "e58fe3d1-2652-4c3c-8432-caf5b7148a09"
                  ],
                  "conflicts": 1
                }
              ],
              "downtimes": []
            }
          ]
        }
      }
    ]
  }
```

### HTTP Request

`PUT /api/4/orders/{id}`

### Request params

This request accepts the following parameters:

Name | Description
-- | --
`fields[]` | **array** <br>List of comma separated fields to include instead of the default fields. `?fields[orders]=created_at,updated_at,number`
`include` | **string** <br>List of comma seperated relationships to sideload. `?include=barcode,coupon,customer`


### Request body

This request accepts the following body:

Name | Description
-- | --
`data[attributes][billing_address_property_id]` | **uuid** <br>The UUID of the address [Property](https://developers.booqable.com/v4.html#properties) to use as the billing address. The property must be of type `address` and should belong either to the order or to the customer.<br>See [Setting Delivery and Billing Addresses](https://developers.booqable.com/v4.html#orders-setting-delivery-and-billing-addresses) for details on how to set addresses. 
`data[attributes][confirm_shortage]` | **boolean** <br>When set to `true`, this confirms a shortage warning during an update operation. Use this parameter when you receive a shortage warning but want to proceed with the update despite the shortage. Overriding shortage is only possible when the affected [ProductGroup](https://developers.booqable.com/v4.html#product-groups) is configured to allow shortage. 
`data[attributes][coupon_id]` | **uuid** <br>The [Coupon](https://developers.booqable.com/v4.html#coupons) added to this Order. 
`data[attributes][customer_id]` | **uuid** <br>The [Customer](https://developers.booqable.com/v4.html#customers) this Order is for. 
`data[attributes][delivery_address]` | **string** <br>**Read-only.** A formatted string representation of the delivery address. This attribute cannot be written to directly.<br>To set the delivery address, use either `delivery_address_property_id` to reference an existing address [Property](https://developers.booqable.com/v4.html#properties), or use `properties_attributes` to create the address inline. See [Setting Delivery and Billing Addresses](https://developers.booqable.com/v4.html#orders-setting-delivery-and-billing-addresses) for detailed examples. 
`data[attributes][delivery_address_property_id]` | **uuid** <br>The UUID of the address [Property](https://developers.booqable.com/v4.html#properties) to use as the delivery address. Required when `fulfillment_type` is `delivery`. The property must be of type `address` and should belong either to the order or to the customer.<br>See [Setting Delivery and Billing Addresses](https://developers.booqable.com/v4.html#orders-setting-delivery-and-billing-addresses) for details on how to set addresses. 
`data[attributes][deposit_type]` | **enum** <br>How deposit is calculated.<br> One of: `none`, `percentage_total`, `percentage`, `fixed`.
`data[attributes][deposit_value]` | **float** <br>The value to use for `deposit_type`. 
`data[attributes][discount_type]` | **enum** <br>Type of discount.<br> One of: `percentage`, `fixed`.
`data[attributes][discount_value]` | **float** <br>The value to use for `discount_type`. 
`data[attributes][dismiss_coupon_errors]` | **boolean** <br>When set to `true`, dismisses the coupon error warnings on the order and clears the stored coupon errors. 
`data[attributes][fulfillment_type]` | **enum** <br>Indicates the process used to fulfill this order. Values can be `pickup` (customer collects items from a location) or `delivery` (items are delivered to the customer's address). This affects which address fields are required and whether delivery charges apply.<br> One of: `pickup`, `delivery`.
`data[attributes][order_delivery_rate_attributes]` | **hash** <br>Assign this attribute to create/update the order delivery rate as subresource of order in a single request. 
`data[attributes][order_delivery_rate_id]` | **uuid** <br>The id of the order delivery rate. 
`data[attributes][override_period_restrictions]` | **boolean** <br>Force free period selection when there are restrictions enabled for the order period picker. 
`data[attributes][properties_attributes][]` | **array** <br>Create or update [Properties](https://developers.booqable.com/v4.html#properties) as part of the order in a single request. This is useful for setting custom fields and addresses inline without creating separate property resources first.<br>To set a delivery or billing address, include a property with `identifier` set to `delivery_address` or `billing_address` and provide the address fields (`address1`, `city`, `zipcode`, `country`, etc.). The order will automatically link to this address via `delivery_address_property_id` or `billing_address_property_id`.<br>See [Setting Delivery and Billing Addresses](https://developers.booqable.com/v4.html#orders-setting-delivery-and-billing-addresses) for complete examples and [Properties](https://developers.booqable.com/v4.html#properties) for all available address fields. 
`data[attributes][start_location_id]` | **uuid** <br>The [Location](https://developers.booqable.com/v4.html#locations) where the customer will pick up the items. 
`data[attributes][starts_at]` | **datetime** <br>When items become unavailable, changing this value may result in shortages
`data[attributes][status]` | **enum** <br>Simplified status of the order. An order can be in a mixed state (i.e. partially started or stopped).<br>The `statuses` attribute contains the full list of current statuses, and `status_counts` specifies how many items are in each state.<br>This attribute can only be written when creating an order. Accepted statuses are `new`, `draft` and `reserved`.<br> One of: `new`, `draft`, `reserved`, `started`, `stopped`, `archived`, `canceled`.
`data[attributes][stop_location_id]` | **uuid** <br>The [Location](https://developers.booqable.com/v4.html#locations) where the customer will return the items. 
`data[attributes][stops_at]` | **datetime** <br>When items become available, changing this value may result in shortages
`data[attributes][tag_list]` | **array[string]** <br>Case insensitive tag list. 
`data[attributes][tax_region_id]` | **uuid** <br>[TaxRegion](https://developers.booqable.com/v4.html#tax-regions) applied to this Order. 


### Includes

This request accepts the following includes:

<ul>
  <li><code>barcode</code></li>
  <li><code>coupon</code></li>
  <li>
    <code>customer</code>
    <ul>
      <li><code>merge_suggestion_customer</code></li>
      <li><code>payment_methods</code></li>
      <li><code>properties</code></li>
    </ul>
  </li>
  <li><code>documents</code></li>
  <li>
    <code>lines</code>
    <ul>
      <li>
          <code>item</code>
          <ul>
            <li><code>barcode</code></li>
            <li><code>bundle_items</code></li>
            <li><code>photo</code></li>
            <li><code>properties</code></li>
          </ul>
      </li>
      <li>
          <code>planning</code>
          <ul>
            <li>
                  <code>stock_item_plannings</code>
                  <ul>
                    <li>
                            <code>stock_item</code>
                            <ul>
                              <li><code>barcode</code></li>
                            </ul>
                    </li>
                  </ul>
            </li>
          </ul>
      </li>
      <li><code>tax_category</code></li>
    </ul>
  </li>
  <li><code>notes</code></li>
  <li><code>order_delivery_rate</code></li>
  <li>
    <code>payments</code>
    <ul>
      <li><code>payment_method</code></li>
    </ul>
  </li>
  <li><code>properties</code></li>
  <li><code>start_location</code></li>
  <li><code>stop_location</code></li>
  <li><code>tax_region</code></li>
  <li><code>tax_values</code></li>
</ul>

