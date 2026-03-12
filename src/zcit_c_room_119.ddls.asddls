@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Room Item Consumption View'
@Search.searchable: true
@Metadata.ignorePropagatedAnnotations: true
@Metadata.allowExtensions: true
define view entity ZCIT_C_ROOM_119 
  as projection on ZCIT_I_ROOM_119
{
  key BookingId,
  key RoomNumber,
  @Search.defaultSearchElement: true
  RoomCategory,   /* THIS MUST BE RoomCategory */
  Attachment,
  MimeType,
  FileName,
  LocalCreatedBy,
  LocalCreatedAt,
  LocalLastChangedBy,
  LocalLastChangedAt,
  
  /* Associations */
  _Booking : redirected to parent ZCIT_C_HOTEL_119
}
