@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Hotel Booking Consumption View'
@Search.searchable: true
@Metadata.ignorePropagatedAnnotations: true
@Metadata.allowExtensions: true
define root view entity ZCIT_C_HOTEL_119 
  provider contract transactional_query
  as projection on ZCIT_I_HOTEL_119
{
  @Search.defaultSearchElement: true
  key BookingId,
  GuestName,
  CheckInDate,
  CheckOutDate,
  @Semantics.amount.currencyCode: 'Currency'
  TotalPrice,
  Currency,
  LocalCreatedBy,
  LocalCreatedAt,
  LocalLastChangedBy,
  LocalLastChangedAt,
  
  /* Associations */
  _Rooms : redirected to composition child ZCIT_C_ROOM_119
}
