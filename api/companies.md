# Companies

Every action performed in a Booqable account is scoped to a company.
A company holds information and configuration about an account.

## Fields

 Name | Description
-- | --
`address` | **string** `readonly`<br>The full address. 
`address_line_1` | **string** <br>First address line. 
`address_line_2` | **string** <br>Second address line. 
`billing_address` | **hash** `readonly` `nullable`<br>A hash with the company billing address fields. Use it when fetching the company. See `address` property type for more information. 
`billing_address_attributes` | **hash** `writeonly`<br>A hash with the company billing address fields. Use it when updating the company billing address. See `address` property type for more information. 
`billing_address_city` | **string** <br>City (used for invoices received from Booqable). 
`billing_address_country` | **string** <br>Country (used for invoices received from Booqable). 
`billing_address_line_1` | **string** <br>First address line (used for invoices received from Booqable). 
`billing_address_line_2` | **string** <br>Second address line (used for invoices received from Booqable). 
`billing_address_region` | **string** <br>Region (used for invoices received from Booqable). 
`billing_address_zipcode` | **string** <br>Zipcode (used for invoices received from Booqable). 
`billing_company` | **string** <br>Company name (used for invoices received from Booqable). 
`billing_email` | **string** <br>Used to send billing emails to. 
`city` | **string** <br>City. 
`continent` | **string** `readonly`<br>Continent the company is situated. 
`country` | **string** <br>Country. 
`country_code` | **string** <br>Two-letter country code (ISO 3166-1 alpha-2). 
`created_at` | **datetime** `readonly`<br>When the resource was created.
`credit_balance` | **integer** `readonly` `extra`<br>The credits left for AI translations; 0 while spends have gone past them. Only returned when asked for with `extra_fields`. 
`currency` | **string** <br>Currency of the company. 
`custom_domain` | **string** <br>Custom domain to use for hosted store and checkout. 
`custom_domain_validation` | **hash** `readonly`<br>Validation details for the custom domain. 
`custom_domain_verified` | **boolean** `readonly`<br>Whether every host the `custom_domain` needs answered: the domain itself and, for a root domain, its `www` host. 
`custom_email` | **string** <br>Email address the company wants to send emails from. It is only used once the domain is authenticated; until then, emails fall back to Booqable's sending domain. 
`custom_email_validation` | **hash** `readonly`<br>Ownership, DKIM and Return-Path records for the custom email domain and their verification status. 
`default_store_language` | **string** <br>Language the online store falls back to when the visitor's browser language is not available.<br>A locale such as `nl`, with a region where it matters, such as `pt_BR`. 
`default_timezone` | **string** <br>Company's default timezone.<br>Rental dates and other local timestamps are stored as the date and time at the company's location and are not rewritten when the time zone changes. Only how "now" is interpreted changes, for example for preventing last-minute reservations (`use_order_lag_time`), opening hours, report periods and dates on documents. See [Dates and time zones](https://developers.booqable.com/v4.html#dates-and-time-zones). 
`development` | **boolean** `readonly`<br>Whether this is a development account. 
`email` | **string** <br>Used in customer communication, on documents and as the reply-to address for emails that are being sent. 
`euvat_member` | **boolean** `readonly`<br>Whether company is in an EU VAT member country. 
`favicon_base64` | **string** `writeonly`<br>To upload a favicon send it as a base64 encoded string. 
`favicon_url` | **string** `readonly` `nullable`<br>Company favicon URL. 
`financial_line_1` | **string** <br>First extra financial information line (like bank account) used in customer communication, on documents, and as the reply-to address for emails that are being sent. 
`financial_line_2` | **string** <br>Second extra financial information line (like bank account) used in customer communication, on documents, and as the reply-to address for emails that are being sent. 
`has_to_pay_vat` | **boolean** `readonly`<br>Whether the company has to pay VAT. 
`id` | **uuid** `readonly`<br>Primary key.
`in_eur_country` | **boolean** `readonly`<br>Whether company is in a country that uses EUR. 
`installed_online_store` | **boolean** `readonly`<br>If the online store is installed, this boolean will return true. 
`logo_base64` | **string** `writeonly`<br>To update a logo send it as base64 encoded string. 
`logo_url` | **string** `readonly` `nullable`<br>URL of the uploaded logo. 
`main_address` | **hash** `readonly` `nullable`<br>A hash with the company main address fields. Use it when fetching the company. See `address` property type for more information. 
`main_address_attributes` | **hash** `writeonly`<br>A hash with the company main address fields. Use it when updating the company main address. See `address` property type for more information. 
`market` | **string** `nullable`<br>The market the company operates in. 
`name` | **string** <br>Name of the company. 
`pending_subscription` | **boolean** `readonly`<br>Whether the company has a pending subscription. 
`phone` | **string** <br>Phone number. 
`region` | **string** <br>Region. 
`remove_favicon` | **boolean** `writeonly`<br>Remove current favicon. 
`remove_logo` | **boolean** `writeonly`<br>Remove current logo. 
`shop_theme_id` | **uuid** <br>ID of installed shop theme. 
`shop_theme_published` | **boolean** `readonly`<br>Whether the installed shop theme has been published. When `true`, the website-builder theme is rendered to storefront visitors. When `false`, the storefront falls back to the default booking-page theme. 
`slug` | **string** `readonly`<br>Company's slug, the part of the domain name before `booqable.com`. 
`starter_credits` | **integer** `readonly` `extra` `nullable`<br>The credits the company gets the first time Translate automatically is turned on; empty once it got them. Only returned when asked for with `extra_fields`. 
`store_custom_domain` | **string** `readonly` `nullable`<br>The domain the online store is served on. It is the `custom_domain` when the plan includes custom domains, and `null` otherwise. 
`subscription` | **hash** `readonly` `extra`<br>Details about the subscription. 
`tenant_token` | **string** `readonly`<br>Public identifier used as the directory prefix of upload URLs. Must not be treated as a secret. 
`third_party_id` | **string** <br>ID used for third party tools. 
`translate_automatically` | **boolean** <br>Whether the AI translates the store's texts into its other languages, spending credits. Turning it on grants the starter credits the first time and translates what is not translated yet. Only employees with the `account` permission can change it. 
`translation_instructions` | **string** <br>Custom instructions, such as tone of voice, applied to every language that is auto-translated for the company. 
`updated_at` | **datetime** `readonly`<br>When the resource was last updated.
`use_billing_address` | **boolean** <br>Whether to use billing address on invoices received from Booqable. 
`vat_number` | **string** <br>Company's VAT number, used in customer communication and to define tax exempts. 
`vat_reverse_charge_applicable` | **boolean** `readonly`<br>Whether VAT reverse charge is applicable for the company. 
`vat_validation_status` | **string** `readonly`<br>Status of the VAT number validation. 
`website` | **string** <br>Website. 
`zipcode` | **string** <br>Zipcode. 


## Fetch a company


> How to fetch a company:

```shell
  curl --get 'https://example.booqable.com/api/4/companies/current'
       --header 'content-type: application/json'
```

> A 200 status response looks like this:

```json
  {
    "data": {
      "id": "9391cc27-0209-4fb5-8077-0e7af94f571d",
      "type": "companies",
      "attributes": {
        "created_at": "2025-12-03T02:00:00.000000+00:00",
        "updated_at": "2025-12-03T02:00:00.000000+00:00",
        "name": "iRent",
        "slug": "irent",
        "email": "mail77@company.com",
        "billing_email": null,
        "phone": null,
        "website": null,
        "address_line_1": null,
        "address_line_2": null,
        "zipcode": null,
        "city": null,
        "region": null,
        "country": "Netherlands",
        "country_code": null,
        "market": "AV / Camera",
        "use_billing_address": false,
        "billing_company": null,
        "billing_address_line_1": null,
        "billing_address_line_2": null,
        "billing_address_zipcode": null,
        "billing_address_city": null,
        "billing_address_region": null,
        "billing_address_country": null,
        "logo_url": null,
        "favicon_url": null,
        "default_timezone": "UTC",
        "currency": "usd",
        "financial_line_1": null,
        "financial_line_2": null,
        "vat_number": null,
        "in_eur_country": false,
        "euvat_member": false,
        "has_to_pay_vat": false,
        "vat_reverse_charge_applicable": false,
        "vat_validation_status": "pending",
        "continent": null,
        "custom_domain": null,
        "custom_domain_validation": null,
        "custom_domain_verified": false,
        "store_custom_domain": null,
        "custom_email": null,
        "custom_email_validation": null,
        "development": false,
        "default_store_language": "en",
        "translation_instructions": null,
        "translate_automatically": false,
        "shop_theme_id": null,
        "shop_theme_published": false,
        "installed_online_store": false,
        "tenant_token": "WAKhkTqg89NFah4BRwzc2dSx",
        "pending_subscription": false,
        "address": "Netherlands",
        "main_address": null,
        "billing_address": null,
        "third_party_id": "9391cc27-0209-4fb5-8077-0e7af94f571d"
      }
    },
    "meta": {}
  }
```

### HTTP Request

`GET /api/4/companies/current`

### Request params

This request accepts the following parameters:

Name | Description
-- | --
`extra_fields[]` | **array** <br>List of comma separated fields to include in addition to the default fields. `?extra_fields[companies]=credit_balance,starter_credits,subscription`
`fields[]` | **array** <br>List of comma separated fields to include instead of the default fields. `?fields[companies]=created_at,updated_at,name`


### Includes

This request does not accept any includes
## Fetch subscription details

The subscription has the following fields:

Name | Description
-- | --
`trial_ends_at` | **Datetime** `readonly`<br>When the trial ends
`activated` | **Boolean** `readonly`<br>Whether subscription is active
`suspended` | **Boolean** `readonly`<br>Whether account is suspended
`canceled` | **Boolean** `readonly`<br>Whether subscription is canceled
`canceled_at` | **Datetime** `readonly`<br>When the subscription is canceled (can also be in the future)
`on_hold` | **Boolean** `readonly`<br>Whether account is on-hold
`needs_activation` | **Boolean** `readonly`<br>Whether account needs to activate a subscription
`legacy` | **Datetime** `readonly`<br>Whether it's a legacy subscription
`product` | **String** `readonly`<br>Which product is active, one of `Essential`, `Pro`, `Premium`, `Legacy`
`plan_id` | **String** `readonly`<br>ID of the product (used internally by Booqable)
`interval` | **String** `readonly`<br>Billing interval, one of `month`, `year`
`current_period_end` | **Datetime** `readonly`<br>When the current billing period ends
`quantity` | **Integer** `readonly`<br>Quantity of the subscription (used for legacy subscriptions to buy seats)
`extra_employees` | **Integer** `readonly`<br>Extra employees billed for
`extra_locations` | **Integer** `readonly`<br>Extra locations billed for
`amount_in_cents` | **Integer** `readonly`<br>Amount in cents
`discount_in_cents` | **Integer** `readonly`<br>Discount in cents
`balance_in_cents` | **Integer** `readonly`<br>Balance in cents, will be deducted from the next invoice(s)
`coupon` | **String** `readonly`<br>Coupon that's currently active
`coupon_percent_off` | **String*** readonly <br/>Percentage of discount on the current active coupon
`coupon_duration` | **String*** readonly <br/>Duration type of the current active coupon, one of `forever`, `once`, `repeating`
`coupon_duration_in_months` | **String*** readonly <br/>Amount of months the coupon is active. Only present when coupon duration is `repeating`.
`strategy` | **String** `readonly`<br>Billing strategy, one of `send_invoice`, `charge_automatically`
`source` | **Hash** `readonly`<br>Information about the payment source
`enabled_features` | **Hash** `readonly`<br>Beta features that are currently enabled
`allowed_features` | **Hash** `readonly`<br>List of allowed features for plan
`restrictions` | **Hash** `readonly`<br>Restrictions applied to this account

> How to fetch details about the company its subscription:

```shell
  curl --get 'https://example.booqable.com/api/4/companies/current'
       --header 'content-type: application/json'
       --data-urlencode 'extra_fields[companies]=subscription'
       --data-urlencode 'fields[companies]=subscription'
```

> A 200 status response looks like this:

```json
  {
    "data": {
      "id": "b962f1eb-9fbc-42f9-81ac-a12d0b5a2174",
      "type": "companies",
      "attributes": {
        "subscription": {
          "trial_ends_at": "2019-05-03T10:16:00.000000+00:00",
          "activated": true,
          "activated_at": null,
          "active_subscription": true,
          "suspended": false,
          "canceled": false,
          "canceled_at": null,
          "on_hold": false,
          "plan_identifier": "custom",
          "plan_pricing_strategy": "start_grow_scale_custom",
          "active_subscription_plan_and_interval": "custom_month",
          "interval": "month",
          "current_period_end": null,
          "extra_employees": 0,
          "extra_employees_left": 19,
          "extra_locations": 0,
          "addons": [
            "online_bookings",
            "website_builder",
            "mobile_app",
            "sso",
            "ip_restrictions",
            "2fa_enforcing",
            "barcodes"
          ],
          "checkout_settings": {},
          "amount_in_cents": 51200,
          "discount_in_cents": 0,
          "balance_in_cents": 0,
          "coupon": null,
          "coupon_intervals": null,
          "coupon_plans": null,
          "coupon_percent_off": null,
          "coupon_duration": null,
          "coupon_duration_in_months": null,
          "strategy": "charge_automatically",
          "source": null,
          "pricing_strategy": null,
          "enabled_features": [],
          "allowed_features": [
            "destroy_bundles",
            "bundles",
            "coupons",
            "sales_items",
            "buffer_times",
            "notes",
            "packing_slips",
            "product_history",
            "away_mode",
            "custom_domain",
            "availability_reports",
            "fulfillment_reports",
            "website_integration",
            "product_performance_report",
            "emails_bcc",
            "custom_email",
            "manual_email_templates",
            "cross_sell",
            "advanced_pricing",
            "prevent_last_minute_reservations",
            "customer_discount_percentage",
            "product_security_deposit",
            "coupons_advanced",
            "invoice_due_dates",
            "reports",
            "downtimes",
            "permissions",
            "exports",
            "zapier",
            "custom_scripts",
            "customer_report",
            "roi_reports",
            "company_performance_report",
            "esignatures",
            "api",
            "address_autocomplete",
            "automations",
            "product_shortage_limits",
            "remove_powered_by",
            "activity_logs",
            "2fa_enforcing",
            "website_builder",
            "mobile_app",
            "tap_to_pay",
            "sso",
            "iprestrictions",
            "barcodes"
          ],
          "features_excluded_during_trial": [
            "emails_bcc",
            "custom_email",
            "custom_scripts"
          ],
          "restrictions": {
            "employees": 20,
            "email_max_recipients": 2000,
            "rate_limit_max": 250,
            "rate_limit_period": 60,
            "api_monthly_calls": 1000000,
            "ai_monthly_tokens": 8000000,
            "locations": 1,
            "allow_extra_locations": true,
            "allow_extra_employees": true,
            "manual_email_templates": null,
            "custom_fields": null,
            "tags": null,
            "away_modes": null,
            "automations": null
          },
          "currency": "usd",
          "current_currency": "usd",
          "api_usage_count": 0,
          "help_call": {
            "kind": "sales",
            "url": "https://meetings.hubspot.com/bq/sales-meeting"
          }
        }
      }
    },
    "meta": {}
  }
```

### HTTP Request

`GET /api/4/companies/current`

### Request params

This request accepts the following parameters:

Name | Description
-- | --
`extra_fields[]` | **array** <br>List of comma separated fields to include in addition to the default fields. `?extra_fields[companies]=credit_balance,starter_credits,subscription`
`fields[]` | **array** <br>List of comma separated fields to include instead of the default fields. `?fields[companies]=created_at,updated_at,name`


### Includes

This request does not accept any includes
## Update a company


> How to update a company:

```shell
  curl --request PUT
       --url 'https://example.booqable.com/api/4/companies/current'
       --header 'content-type: application/json'
       --data '{
         "data": {
           "id": "39b6d9bd-03cc-4869-8a7a-9e3ca8f59712",
           "type": "companies",
           "attributes": {
             "name": "iRent LLC"
           }
         }
       }'
```

> A 200 status response looks like this:

```json
  {
    "data": {
      "id": "39b6d9bd-03cc-4869-8a7a-9e3ca8f59712",
      "type": "companies",
      "attributes": {
        "created_at": "2020-02-19T10:28:01.000000+00:00",
        "updated_at": "2020-02-19T10:28:01.000000+00:00",
        "name": "iRent LLC",
        "slug": "irent",
        "email": "mail79@company.com",
        "billing_email": null,
        "phone": null,
        "website": null,
        "address_line_1": null,
        "address_line_2": null,
        "zipcode": null,
        "city": null,
        "region": null,
        "country": "Netherlands",
        "country_code": null,
        "market": "AV / Camera",
        "use_billing_address": false,
        "billing_company": null,
        "billing_address_line_1": null,
        "billing_address_line_2": null,
        "billing_address_zipcode": null,
        "billing_address_city": null,
        "billing_address_region": null,
        "billing_address_country": null,
        "logo_url": null,
        "favicon_url": null,
        "default_timezone": "UTC",
        "currency": "usd",
        "financial_line_1": null,
        "financial_line_2": null,
        "vat_number": null,
        "in_eur_country": false,
        "euvat_member": false,
        "has_to_pay_vat": false,
        "vat_reverse_charge_applicable": false,
        "vat_validation_status": "pending",
        "continent": null,
        "custom_domain": null,
        "custom_domain_validation": null,
        "custom_domain_verified": false,
        "store_custom_domain": null,
        "custom_email": null,
        "custom_email_validation": null,
        "development": false,
        "default_store_language": "en",
        "translation_instructions": null,
        "translate_automatically": false,
        "shop_theme_id": null,
        "shop_theme_published": false,
        "installed_online_store": false,
        "tenant_token": "4YtTHxD1mBrdYefzYYXetc25",
        "pending_subscription": false,
        "address": "Netherlands",
        "main_address": null,
        "billing_address": null,
        "third_party_id": "39b6d9bd-03cc-4869-8a7a-9e3ca8f59712"
      }
    },
    "meta": {}
  }
```

### HTTP Request

`PUT /api/4/companies/current`

### Request params

This request accepts the following parameters:

Name | Description
-- | --
`extra_fields[]` | **array** <br>List of comma separated fields to include in addition to the default fields. `?extra_fields[companies]=credit_balance,starter_credits,subscription`
`fields[]` | **array** <br>List of comma separated fields to include instead of the default fields. `?fields[companies]=created_at,updated_at,name`


### Request body

This request accepts the following body:

Name | Description
-- | --
`data[attributes][address_line_1]` | **string** <br>First address line. 
`data[attributes][address_line_2]` | **string** <br>Second address line. 
`data[attributes][billing_address_attributes]` | **hash** <br>A hash with the company billing address fields. Use it when updating the company billing address. See `address` property type for more information. 
`data[attributes][billing_address_city]` | **string** <br>City (used for invoices received from Booqable). 
`data[attributes][billing_address_country]` | **string** <br>Country (used for invoices received from Booqable). 
`data[attributes][billing_address_line_1]` | **string** <br>First address line (used for invoices received from Booqable). 
`data[attributes][billing_address_line_2]` | **string** <br>Second address line (used for invoices received from Booqable). 
`data[attributes][billing_address_region]` | **string** <br>Region (used for invoices received from Booqable). 
`data[attributes][billing_address_zipcode]` | **string** <br>Zipcode (used for invoices received from Booqable). 
`data[attributes][billing_company]` | **string** <br>Company name (used for invoices received from Booqable). 
`data[attributes][billing_email]` | **string** <br>Used to send billing emails to. 
`data[attributes][city]` | **string** <br>City. 
`data[attributes][country]` | **string** <br>Country. 
`data[attributes][country_code]` | **string** <br>Two-letter country code (ISO 3166-1 alpha-2). 
`data[attributes][currency]` | **string** <br>Currency of the company. 
`data[attributes][custom_domain]` | **string** <br>Custom domain to use for hosted store and checkout. 
`data[attributes][custom_email]` | **string** <br>Email address the company wants to send emails from. It is only used once the domain is authenticated; until then, emails fall back to Booqable's sending domain. 
`data[attributes][default_store_language]` | **string** <br>Language the online store falls back to when the visitor's browser language is not available.<br>A locale such as `nl`, with a region where it matters, such as `pt_BR`. 
`data[attributes][default_timezone]` | **string** <br>Company's default timezone.<br>Rental dates and other local timestamps are stored as the date and time at the company's location and are not rewritten when the time zone changes. Only how "now" is interpreted changes, for example for preventing last-minute reservations (`use_order_lag_time`), opening hours, report periods and dates on documents. See [Dates and time zones](https://developers.booqable.com/v4.html#dates-and-time-zones). 
`data[attributes][email]` | **string** <br>Used in customer communication, on documents and as the reply-to address for emails that are being sent. 
`data[attributes][favicon_base64]` | **string** <br>To upload a favicon send it as a base64 encoded string. 
`data[attributes][financial_line_1]` | **string** <br>First extra financial information line (like bank account) used in customer communication, on documents, and as the reply-to address for emails that are being sent. 
`data[attributes][financial_line_2]` | **string** <br>Second extra financial information line (like bank account) used in customer communication, on documents, and as the reply-to address for emails that are being sent. 
`data[attributes][logo_base64]` | **string** <br>To update a logo send it as base64 encoded string. 
`data[attributes][main_address_attributes]` | **hash** <br>A hash with the company main address fields. Use it when updating the company main address. See `address` property type for more information. 
`data[attributes][market]` | **string** <br>The market the company operates in. 
`data[attributes][name]` | **string** <br>Name of the company. 
`data[attributes][phone]` | **string** <br>Phone number. 
`data[attributes][region]` | **string** <br>Region. 
`data[attributes][remove_favicon]` | **boolean** <br>Remove current favicon. 
`data[attributes][remove_logo]` | **boolean** <br>Remove current logo. 
`data[attributes][shop_theme_id]` | **uuid** <br>ID of installed shop theme. 
`data[attributes][third_party_id]` | **string** <br>ID used for third party tools. 
`data[attributes][translate_automatically]` | **boolean** <br>Whether the AI translates the store's texts into its other languages, spending credits. Turning it on grants the starter credits the first time and translates what is not translated yet. Only employees with the `account` permission can change it. 
`data[attributes][translation_instructions]` | **string** <br>Custom instructions, such as tone of voice, applied to every language that is auto-translated for the company. 
`data[attributes][use_billing_address]` | **boolean** <br>Whether to use billing address on invoices received from Booqable. 
`data[attributes][vat_number]` | **string** <br>Company's VAT number, used in customer communication and to define tax exempts. 
`data[attributes][website]` | **string** <br>Website. 
`data[attributes][zipcode]` | **string** <br>Zipcode. 


### Includes

This request does not accept any includes