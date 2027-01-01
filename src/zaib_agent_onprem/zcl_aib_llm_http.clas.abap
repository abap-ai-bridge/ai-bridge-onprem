"! Calls the provider through an SM59 destination of type G: host, port, TLS and proxy come from there.
CLASS zcl_aib_llm_http DEFINITION PUBLIC FINAL CREATE PUBLIC.
  PUBLIC SECTION.
    INTERFACES zif_aib_llm_transport.
    "! Seconds. A reasoning model can take minutes for one answer.
    CONSTANTS default_timeout TYPE i VALUE 300.
  PRIVATE SECTION.
    METHODS fail
      IMPORTING message TYPE string
      RAISING   zcx_aib_llm.
    METHODS fail_with_last_error
      IMPORTING client TYPE REF TO if_http_client
      RAISING   zcx_aib_llm.
ENDCLASS.
CLASS zcl_aib_llm_http IMPLEMENTATION.
  METHOD zif_aib_llm_transport~post.
    DATA client TYPE REF TO if_http_client.
    DATA api_key TYPE string.
    DATA body TYPE xstring.
    " Before the connection opens: a missing key needs no call
    IF request-connection-auth_mode = zif_aib_llm_transport=>auth_mode-own_key.
      api_key = NEW zcl_aib_llm_key( )->read( request-connection ).
    ELSEIF request-connection-auth_mode <> zif_aib_llm_transport=>auth_mode-destination.
      fail( |Connection { request-connection-conn_id } has an unknown AUTH_MODE.| ).
    ENDIF.
    TRY.
        body = zcl_aib_utf8=>encode( request-body ).
      CATCH zcx_aib_json.
        fail( `The request has invalid characters.` ).
    ENDTRY.

    cl_http_client=>create_by_destination(
      EXPORTING destination = request-connection-dest_name
      IMPORTING client      = client
      EXCEPTIONS OTHERS     = 1 ).
    IF sy-subrc <> 0 OR client IS NOT BOUND.
      fail( |Destination { request-connection-dest_name } does not exist in SM59 or you may not use it.| ).
    ENDIF.
    client->propertytype_logon_popup = if_http_client=>co_disabled.
    client->request->set_method( if_http_request=>co_request_method_post ).
    cl_http_utility=>set_request_uri(
      request = client->request
      uri     = COND string( WHEN request-connection-url_path IS NOT INITIAL THEN request-connection-url_path
                             ELSE request-path ) ).
    client->request->set_header_field( name = `content-type` value = `application/json` ).
    LOOP AT request-headers INTO DATA(header).
      client->request->set_header_field( name = header-name value = header-value ).
    ENDLOOP.
    IF api_key IS NOT INITIAL.
      client->request->set_header_field( name  = request-key_header-name
                                         value = request-key_header-value && api_key ).
    ENDIF.
    client->request->set_data( body ).

    client->send(
      EXPORTING  timeout = COND #( WHEN request-connection-timeout_sec > 0 THEN request-connection-timeout_sec
                                   ELSE default_timeout )
      EXCEPTIONS OTHERS  = 1 ).
    IF sy-subrc <> 0.
      fail_with_last_error( client ).
    ENDIF.
    client->receive( EXCEPTIONS OTHERS = 1 ).
    IF sy-subrc <> 0.
      fail_with_last_error( client ).
    ENDIF.
    client->response->get_status( IMPORTING code = result-http_status ).
    result-body = client->response->get_data( ).
    client->close( EXCEPTIONS OTHERS = 1 ).
  ENDMETHOD.

  METHOD fail_with_last_error.
    client->get_last_error( IMPORTING message = DATA(message) ).
    client->close( EXCEPTIONS OTHERS = 1 ).
    fail( |No connection to the provider: { message }| ).
  ENDMETHOD.

  METHOD fail.
    RAISE EXCEPTION TYPE zcx_aib_llm EXPORTING message = message error_type = `connection`.
  ENDMETHOD.
ENDCLASS.
