"! Start with F9 in ADT. Writes a connection and a model alias for this system if they do not exist yet.
"! Contains no API key. Processes come from the maintenance app, demo processes from ai-bridge-demo.
CLASS zcl_aib_agent_setup DEFINITION PUBLIC FINAL CREATE PUBLIC.
  PUBLIC SECTION.
    INTERFACES if_oo_adt_classrun.
ENDCLASS.
CLASS zcl_aib_agent_setup IMPLEMENTATION.
  METHOD if_oo_adt_classrun~main.
    " INSERT, not MODIFY: connection and model belong to the system, an existing row stays
    INSERT zaib_llm_conn FROM @( VALUE #( conn_id = 'ANTHROPIC' status = 'R'
      api_format = zif_aib_llm_factory=>api_format-anthropic dest_name = 'ZAIB_ANTHROPIC'
      auth_mode = zif_aib_llm_transport=>auth_mode-own_key description = 'Anthropic Messages API' ) ).
    INSERT zaib_llm_model FROM @( VALUE #( model_alias = 'STANDARD' conn_id = 'ANTHROPIC'
      model_id = 'claude-opus-5-6' effort = 'medium' description = 'Default model of this system' ) ).
    out->write( `Connection ANTHROPIC and model STANDARD exist. Next: destination ZAIB_ANTHROPIC, SSF ZAIB, API key.` ).
  ENDMETHOD.
ENDCLASS.
