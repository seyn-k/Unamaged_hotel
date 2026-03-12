CLASS lhc_Booking DEFINITION INHERITING FROM cl_abap_behavior_handler.
  PRIVATE SECTION.
    METHODS get_instance_authorizations FOR INSTANCE AUTHORIZATION IMPORTING keys REQUEST requested_authorizations FOR Booking RESULT result.
    METHODS get_global_authorizations FOR GLOBAL AUTHORIZATION IMPORTING REQUEST requested_authorizations FOR Booking RESULT result.
    METHODS create FOR MODIFY IMPORTING entities FOR CREATE Booking.
    METHODS update FOR MODIFY IMPORTING entities FOR UPDATE Booking.
    METHODS delete FOR MODIFY IMPORTING keys FOR DELETE Booking.
    METHODS read FOR READ IMPORTING keys FOR READ Booking RESULT result.
    METHODS lock FOR LOCK IMPORTING keys FOR LOCK Booking.
    METHODS rba_Rooms FOR READ IMPORTING keys_rba FOR READ Booking\_Rooms FULL result_requested RESULT result LINK association_links.
    METHODS cba_Rooms FOR MODIFY IMPORTING entities_cba FOR CREATE Booking\_Rooms.
ENDCLASS.

CLASS lhc_Booking IMPLEMENTATION.
  METHOD get_instance_authorizations. ENDMETHOD.
  METHOD lock. ENDMETHOD.
  METHOD get_global_authorizations.
  ENDMETHOD.

  METHOD create.
    DATA: ls_bhead TYPE zcit_bhead_119.
    LOOP AT entities INTO DATA(ls_entities).
      ls_bhead-client         = sy-mandt.
      ls_bhead-booking_id     = ls_entities-BookingId.
      ls_bhead-guest_name     = ls_entities-GuestName.
      ls_bhead-check_in_date  = ls_entities-CheckInDate.
      ls_bhead-check_out_date = ls_entities-CheckOutDate.
      ls_bhead-total_price    = ls_entities-TotalPrice.
      ls_bhead-currency       = ls_entities-Currency.

      IF ls_bhead-booking_id IS NOT INITIAL.
        SELECT SINGLE * FROM zcit_bhead_119 WHERE booking_id = @ls_bhead-booking_id INTO @DATA(ls_existing).
        IF sy-subrc NE 0.
          DATA(lo_util) = zcl_cit_util_119=>get_instance( ).
          lo_util->set_hdr_value( EXPORTING im_bhead = ls_bhead IMPORTING ex_created = DATA(lv_created) ).
          IF lv_created EQ abap_true.
            APPEND VALUE #( %cid = ls_entities-%cid BookingId = ls_entities-BookingId ) TO mapped-booking.
          ENDIF.
        ELSE.
          APPEND VALUE #( %cid = ls_entities-%cid BookingId = ls_entities-BookingId ) TO failed-booking.
        ENDIF.
      ENDIF.
    ENDLOOP.
  ENDMETHOD.

  METHOD update.
    DATA: ls_bhead TYPE zcit_bhead_119.
    LOOP AT entities INTO DATA(ls_entities).
      ls_bhead-booking_id     = ls_entities-BookingId.
      ls_bhead-guest_name     = ls_entities-GuestName.
      ls_bhead-check_in_date  = ls_entities-CheckInDate.
      ls_bhead-check_out_date = ls_entities-CheckOutDate.
      ls_bhead-total_price    = ls_entities-TotalPrice.
      ls_bhead-currency       = ls_entities-Currency.

      IF ls_bhead-booking_id IS NOT INITIAL.
        SELECT SINGLE * FROM zcit_bhead_119 WHERE booking_id = @ls_bhead-booking_id INTO @DATA(ls_existing).
        IF sy-subrc EQ 0.
          DATA(lo_util) = zcl_cit_util_119=>get_instance( ).
          lo_util->set_hdr_value( EXPORTING im_bhead = ls_bhead IMPORTING ex_created = DATA(lv_created) ).
          IF lv_created EQ abap_true.
            APPEND VALUE #( BookingId = ls_entities-BookingId ) TO mapped-booking.
          ENDIF.
        ELSE.
          APPEND VALUE #( BookingId = ls_entities-BookingId ) TO failed-booking.
        ENDIF.
      ENDIF.
    ENDLOOP.
  ENDMETHOD.

  METHOD delete.
    DATA ls_bhead TYPE zcl_cit_util_119=>ty_bhead.
    DATA(lo_util) = zcl_cit_util_119=>get_instance( ).
    LOOP AT keys INTO DATA(ls_key).
      CLEAR ls_bhead.
      ls_bhead-booking_id = ls_key-BookingId.
      lo_util->set_hdr_t_deletion( EXPORTING im_booking = ls_bhead ).
      lo_util->set_hdr_deletion_flag( EXPORTING im_delete = abap_true ).
      APPEND VALUE #( BookingId = ls_key-BookingId ) TO mapped-booking.
    ENDLOOP.
  ENDMETHOD.

  METHOD read.
    LOOP AT keys INTO DATA(ls_key).
      SELECT SINGLE * FROM zcit_bhead_119 WHERE booking_id = @ls_key-BookingId INTO @DATA(ls_hdr).
      IF sy-subrc = 0.
        APPEND CORRESPONDING #( ls_hdr ) TO result.
      ENDIF.
    ENDLOOP.
  ENDMETHOD.

  METHOD rba_Rooms.
    LOOP AT keys_rba INTO DATA(ls_key).
      SELECT * FROM zcit_bitem_119 WHERE booking_id = @ls_key-BookingId INTO TABLE @DATA(lt_items).
      LOOP AT lt_items INTO DATA(ls_item).
        APPEND CORRESPONDING #( ls_item ) TO result.
        APPEND VALUE #( source-BookingId = ls_key-BookingId target-BookingId = ls_item-booking_id target-RoomNumber = ls_item-room_number ) TO association_links.
      ENDLOOP.
    ENDLOOP.
  ENDMETHOD.

  METHOD cba_Rooms.
    DATA ls_bitem TYPE zcit_bitem_119.
    LOOP AT entities_cba INTO DATA(ls_entities_cba).
      LOOP AT ls_entities_cba-%target INTO DATA(ls_target).
        ls_bitem-client      = sy-mandt.
        ls_bitem-booking_id  = ls_target-BookingId.
        ls_bitem-room_number = ls_target-RoomNumber.
        ls_bitem-room_type   = ls_target-RoomCategory.  " <--- SYNTAX FIX
        ls_bitem-attachment  = ls_target-Attachment.
        ls_bitem-mimetype    = ls_target-MimeType.
        ls_bitem-filename    = ls_target-FileName.

        IF ls_bitem-booking_id IS NOT INITIAL AND ls_bitem-room_number IS NOT INITIAL.
          SELECT SINGLE * FROM zcit_bitem_119 WHERE booking_id = @ls_bitem-booking_id AND room_number = @ls_bitem-room_number INTO @DATA(ls_existing).
          IF sy-subrc NE 0.
            DATA(lo_util) = zcl_cit_util_119=>get_instance( ).
            lo_util->set_itm_value( EXPORTING im_bitem = ls_bitem IMPORTING ex_created = DATA(lv_created) ).
            IF lv_created EQ abap_true.
              APPEND VALUE #( %cid = ls_target-%cid BookingId = ls_target-BookingId RoomNumber = ls_target-RoomNumber ) TO mapped-room.
            ENDIF.
          ELSE.
            APPEND VALUE #( %cid = ls_target-%cid BookingId = ls_target-BookingId RoomNumber = ls_target-RoomNumber ) TO failed-room.
          ENDIF.
        ENDIF.
      ENDLOOP.
    ENDLOOP.
  ENDMETHOD.
ENDCLASS.

CLASS lsc_ZCIT_I_HOTEL_119 DEFINITION INHERITING FROM cl_abap_behavior_saver.
  PROTECTED SECTION.
    METHODS finalize REDEFINITION.
    METHODS check_before_save REDEFINITION.
    METHODS save REDEFINITION.
    METHODS cleanup REDEFINITION.
    METHODS cleanup_finalize REDEFINITION.
ENDCLASS.

CLASS lsc_ZCIT_I_HOTEL_119 IMPLEMENTATION.
  METHOD finalize. ENDMETHOD.
  METHOD check_before_save. ENDMETHOD.
  METHOD cleanup_finalize. ENDMETHOD.

  METHOD save.
    DATA(lo_util) = zcl_cit_util_119=>get_instance( ).
    lo_util->get_hdr_value( IMPORTING ex_bhead = DATA(ls_bhead) ).
    lo_util->get_itm_value( IMPORTING ex_bitem = DATA(ls_bitem) ).
    lo_util->get_hdr_t_deletion( IMPORTING ex_bookings = DATA(lt_del_header) ).
    lo_util->get_itm_t_deletion( IMPORTING ex_rooms = DATA(lt_del_items) ).
    lo_util->get_deletion_flags( IMPORTING ex_hdr_del = DATA(lv_hdr_del) ).

    IF ls_bhead IS NOT INITIAL. MODIFY zcit_bhead_119 FROM @ls_bhead. ENDIF.
    IF ls_bitem IS NOT INITIAL. MODIFY zcit_bitem_119 FROM @ls_bitem. ENDIF.

    IF lv_hdr_del = abap_true.
      LOOP AT lt_del_header INTO DATA(ls_del_hdr).
        DELETE FROM zcit_bhead_119 WHERE booking_id = @ls_del_hdr-booking_id.
        DELETE FROM zcit_bitem_119 WHERE booking_id = @ls_del_hdr-booking_id.
      ENDLOOP.
    ELSE.
      LOOP AT lt_del_header INTO ls_del_hdr.
        DELETE FROM zcit_bhead_119 WHERE booking_id = @ls_del_hdr-booking_id.
      ENDLOOP.
      LOOP AT lt_del_items INTO DATA(ls_del_itm).
        DELETE FROM zcit_bitem_119 WHERE booking_id = @ls_del_itm-booking_id AND room_number = @ls_del_itm-room_number.
      ENDLOOP.
    ENDIF.
  ENDMETHOD.

  METHOD cleanup. zcl_cit_util_119=>get_instance( )->cleanup_buffer( ). ENDMETHOD.
ENDCLASS.
