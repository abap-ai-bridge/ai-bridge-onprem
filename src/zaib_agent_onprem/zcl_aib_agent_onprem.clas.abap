"! Entry point for ABAP programs: ZCL_AIB_AGENT_ONPREM=>CREATE( )->RUN( process = ... input = ... )
CLASS zcl_aib_agent_onprem DEFINITION PUBLIC FINAL CREATE PRIVATE.
  PUBLIC SECTION.
    CLASS-METHODS create
      RETURNING VALUE(result) TYPE REF TO zif_aib_agent.
ENDCLASS.
CLASS zcl_aib_agent_onprem IMPLEMENTATION.
  METHOD create.
    DATA(catalog) = NEW zcl_aib_catalog( ).
    DATA(tx) = NEW zcl_aib_tx( ).
    result = NEW zcl_aib_agent( auth        = NEW zcl_aib_agent_auth( )
                                store       = NEW zcl_aib_agent_store( )
                                llm_factory = NEW zcl_aib_llm_factory( NEW zcl_aib_llm_http( ) )
                                catalog     = catalog
                                invoker     = NEW zcl_aib_invoker( catalog    = catalog
                                                                   authorizer = NEW zcl_aib_authorizer( )
                                                                   factory    = NEW zcl_aib_factory( )
                                                                   limiter    = NEW zcl_aib_limiter( )
                                                                   audit      = NEW zcl_aib_audit( )
                                                                   tx         = tx )
                                tx          = tx ).
  ENDMETHOD.
ENDCLASS.
