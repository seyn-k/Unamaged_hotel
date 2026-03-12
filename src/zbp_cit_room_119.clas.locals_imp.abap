CLASS lhc_Room DEFINITION INHERITING FROM cl_abap_behavior_handler.
  PRIVATE SECTION.
    METHODS update FOR MODIFY IMPORTING entities FOR UPDATE Room.
    METHODS delete FOR MODIFY IMPORTING keys FOR DELETE Room.
    METHODS read FOR READ IMPORTING keys FOR READ Room RESULT result.
    METHODS rba_Booking FOR READ IMPORTING keys_rba FOR READ Room\_Booking FULL result_requested RESULT result LINK association_links.
ENDCLASS.

CLASS lhc_Room IMPLEMENTATION.
  METHOD update.
    DATA: ls_bitem TYPE zcit_bitem_119.
    LOOP AT entities INTO DATA(ls_entities).
      ls_bitem-booking_id  = ls_entities-BookingId.
      ls_bitem-room_number = ls_entities-RoomNumber.
      ls_bitem-room_type   = ls_entities-RoomCategory.  " <--- SYNTAX FIX
      ls_bitem-attachment  = ls_entities-Attachment.
      ls_bitem-mimetype    = ls_entities-MimeType.
      ls_bitem-filename    = ls_entities-FileName.

      IF ls_bitem-booking_id IS NOT INITIAL AND ls_bitem-room_number IS NOT INITIAL.
        SELECT SINGLE * FROM zcit_bitem_119 WHERE booking_id = @ls_bitem-booking_id AND room_number = @ls_bitem-room_number INTO @DATA(ls_existing).
        IF sy-subrc EQ 0.
          DATA(lo_util) = zcl_cit_util_119=>get_instance( ).
          lo_util->set_itm_value( EXPORTING im_bitem = ls_bitem IMPORTING ex_created = DATA(lv_created) ).
          IF lv_created EQ abap_true.
            APPEND VALUE #( BookingId = ls_entities-BookingId RoomNumber = ls_entities-RoomNumber ) TO mapped-room.
          ENDIF.
        ELSE.
          APPEND VALUE #( BookingId = ls_entities-BookingId RoomNumber = ls_entities-RoomNumber ) TO failed-room.
        ENDIF.
      ENDIF.
    ENDLOOP.
  ENDMETHOD.

  METHOD delete.
    DATA ls_bitem TYPE zcl_cit_util_119=>ty_bitem.
    DATA(lo_util) = zcl_cit_util_119=>get_instance( ).
    LOOP AT keys INTO DATA(ls_key).
      CLEAR ls_bitem.
      ls_bitem-booking_id = ls_key-BookingId.
      ls_bitem-room_number = ls_key-RoomNumber.
      lo_util->set_itm_t_deletion( im_room = ls_bitem ).
      APPEND VALUE #( BookingId = ls_key-BookingId RoomNumber = ls_key-RoomNumber ) TO mapped-room.
    ENDLOOP.
  ENDMETHOD.

  METHOD read. ENDMETHOD.
  METHOD rba_Booking. ENDMETHOD.
ENDCLASS.
