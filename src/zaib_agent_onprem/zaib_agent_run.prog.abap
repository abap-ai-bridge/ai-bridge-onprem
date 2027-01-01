*&---------------------------------------------------------------------*
*& Runs a process with one question and shows the answer
*&---------------------------------------------------------------------*
REPORT zaib_agent_run.

PARAMETERS p_proc TYPE zaib_process-access_id OBLIGATORY.
PARAMETERS p_input TYPE c LENGTH 255 LOWER CASE OBLIGATORY VISIBLE LENGTH 60.

INITIALIZATION.
  %_p_proc_%_app_%-text = 'Process'.
  %_p_input_%_app_%-text = 'Question'.

START-OF-SELECTION.
  DATA(result) = zcl_aib_agent_onprem=>create( )->run( process = CONV #( p_proc )
                                                       input   = CONV #( p_input ) ).
  SPLIT result-text AT cl_abap_char_utilities=>newline INTO TABLE DATA(lines).
  INSERT LINES OF VALUE string_table(
    ( |Status { result-status } { result-message }| )
    ( |Model calls { result-steps }, tokens in { result-input_tokens }, out { result-output_tokens }| )
    ( |Run { result-run_id }| )
    ( `` ) ) INTO lines INDEX 1.

  " A spool list can have only 80 columns, SAP cuts off what is longer
  DATA(width) = nmax( val1 = 40 val2 = sy-linsz - 1 ).
  " Without this, WRITE leaves out empty lines
  SET BLANK LINES ON.
  LOOP AT lines INTO DATA(line).
    WHILE strlen( line ) > width.
      DATA(cut) = find( val = substring( val = line len = width ) sub = ` ` occ = -1 ).
      IF cut <= 0.
        cut = width.
      ENDIF.
      WRITE / substring( val = line len = cut ).
      line = shift_left( val = substring( val = line off = cut ) sub = ` ` ).
    ENDWHILE.
    WRITE / line.
  ENDLOOP.
