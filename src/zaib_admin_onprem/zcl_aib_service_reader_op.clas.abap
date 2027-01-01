"! Like the superclass, but with the XCO library of Standard ABAP. It also sees service definitions and views
"! in the software component HOME and those of SAP. ZCL_AIB_SERVICE_READER uses this class if it exists.
CLASS zcl_aib_service_reader_op DEFINITION PUBLIC INHERITING FROM zcl_aib_service_reader FINAL CREATE PUBLIC.
  PUBLIC SECTION.
    METHODS service_definition REDEFINITION.
    METHODS entity REDEFINITION.
    METHODS view REDEFINITION.
    METHODS view_entity REDEFINITION.
    METHODS annotations REDEFINITION.
ENDCLASS.
CLASS zcl_aib_service_reader_op IMPLEMENTATION.
  METHOD service_definition.
    result = xco_abap_repository=>object->srvd->for( CONV #( name ) ).
  ENDMETHOD.

  METHOD entity.
    result = xco_cds=>entity( CONV #( name ) ).
  ENDMETHOD.

  METHOD view.
    result = xco_cds=>view( CONV #( name ) ).
  ENDMETHOD.

  METHOD view_entity.
    result = xco_cds=>view_entity( CONV #( name ) ).
  ENDMETHOD.

  METHOD annotations.
    result = xco_cds=>annotations->aggregated->of( target ).
  ENDMETHOD.
ENDCLASS.
