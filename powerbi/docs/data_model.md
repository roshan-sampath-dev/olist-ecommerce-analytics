# Power BI Data Model

## Recommended star schema

```text
DimDate
   |
FactOrders ---- FactSales ---- DimProduct
   |                 |
   |                 +--------- DimSeller
   |
   +---- DimCustomer
   |
   +---- FactPayments
   |
   +---- FactReviews
```

Fact tables store observations or transactions. Dimension tables store stable descriptive attributes.

## Tables

### FactOrders

Grain: one row per `order_id`.

Key fields:

- `OrderKey` surrogate or `OrderId`
- `CustomerKey`
- `PurchaseDateKey`
- `ApprovedDateKey`
- `CarrierDateKey`
- `CustomerDeliveryDateKey`
- `EstimatedDeliveryDateKey`
- `OrderStatus`
- `CustomerUniqueId`

### FactSales

Grain: one row per `order_id`, `order_item_id`.

Key fields:

- `OrderItemKey`
- `OrderKey`
- `ProductKey`
- `SellerKey`
- `ShippingLimitDateKey`
- `ItemPrice`
- `FreightValue`

### FactPayments

Grain: one row per `order_id`, `payment_sequential`.

Key fields:

- `PaymentKey`
- `OrderKey`
- `PaymentType`
- `PaymentInstallments`
- `PaymentValue`

### FactReviews

Grain: source review key plus order. The source `review_id` is not unique, so use `ReviewId + OrderId` or a surrogate key.

Key fields:

- `ReviewKey`
- `OrderKey`
- `ReviewScore`
- `ReviewCreationDateKey`

## Dimensions

### DimDate

Create from the earliest relevant purchase date through the latest relevant estimated or delivery date. Do not derive dates from one transaction table only.

Required columns:

- `DateKey` integer `YYYYMMDD`
- `Date`
- `Year`
- `Quarter`
- `QuarterLabel`
- `MonthNumber`
- `MonthName`
- `MonthStart`
- `YearMonth`
- `YearMonthSort`
- `IsCompleteMonth`

Mark `DimDate[Date]` as the date table.

### DimCustomer

- `CustomerKey`
- `CustomerId`
- `CustomerUniqueId`
- `CustomerCity`
- `CustomerState`
- `CustomerZipPrefix`

Do not use `customer_id` for repeat-customer logic because it is a per-order address/customer identifier. Use `customer_unique_id`.

### DimProduct

- `ProductKey`
- `ProductId`
- Portuguese category
- English category
- `CategoryLabel`
- Product dimensions and physical attributes

For blank or unmapped categories, set `CategoryLabel = "Unclassified"` or `"Unmapped Category"` consistently.

### DimSeller

- `SellerKey`
- `SellerId`
- `SellerCity`
- `SellerState`
- `SellerZipPrefix`

### DimCustomerLocation

Do not build this from the duplicated geolocation table. Use customer state and city from `DimCustomer` for this dashboard. If a map is added later, aggregate geolocation separately and retain no one-to-many geographic relationship between ZIP prefix and coordinates.

## Relationships

| From | To | Cardinality | Filter direction |
|---|---|---:|---|
| DimDate[DateKey] | FactOrders[PurchaseDateKey] | 1:* | DimDate → FactOrders |
| DimCustomer[CustomerKey] | FactOrders[CustomerKey] | 1:* | DimCustomer → FactOrders |
| FactOrders[OrderKey] | FactSales[OrderKey] | 1:* | FactOrders → FactSales |
| DimProduct[ProductKey] | FactSales[ProductKey] | 1:* | DimProduct → FactSales |
| DimSeller[SellerKey] | FactSales[SellerKey] | 1:* | DimSeller → FactSales |
| FactOrders[OrderKey] | FactPayments[OrderKey] | 1:* | FactOrders → FactPayments |
| FactOrders[OrderKey] | FactReviews[OrderKey] | 1:* | FactOrders → FactReviews |

Keep all relationships single-direction and inactive if another date role is required. Do not activate a second date relationship without a named DAX `USERELATIONSHIP` measure.

## Relationship cautions

- Do not connect payments directly to order items. A payment fact at order grain would overcount item revenue if multiplied across item rows.
- Do not connect reviews directly to products or sellers; the source grain is one or more reviews per order.
- Do not create relationships using geolocation ZIP prefixes because source coordinates are duplicated.
- Do not create a many-to-many category relationship. Resolve category labels in `DimProduct`.
- Do not use bidirectional filter direction unless a specific many-to-many customer requirement has been documented and tested.
