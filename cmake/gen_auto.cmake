# Generate all auto/ headers and sources from scheme.tlo.
# Usage: cmake -DTOOL=... -DTLO=... -DOUT_DIR=... -DOUTPUTS="gen:file|..." -P gen_auto.cmake
if(NOT DEFINED TOOL OR NOT DEFINED TLO OR NOT DEFINED OUT_DIR OR NOT DEFINED OUTPUTS)
  message(FATAL_ERROR "gen_auto.cmake requires TOOL, TLO, OUT_DIR and OUTPUTS")
endif()

string(REPLACE "|" ";" _outputs "${OUTPUTS}")
set(_created)
foreach(_entry IN LISTS _outputs)
  string(REPLACE ":" ";" _pair "${_entry}")
  list(GET _pair 0 _gen)
  list(GET _pair 1 _file)
  execute_process(COMMAND "${TOOL}" -g "${_gen}" "${TLO}"
                  OUTPUT_FILE "${OUT_DIR}/${_file}"
                  RESULT_VARIABLE _rc)
  if(NOT _rc EQUAL 0)
    file(REMOVE "${OUT_DIR}/${_file}")
    foreach(_cleanup IN LISTS _created)
      file(REMOVE "${OUT_DIR}/${_cleanup}")
    endforeach()
    message(FATAL_ERROR "${TOOL} -g ${_gen} failed with exit code ${_rc}")
  endif()
  list(APPEND _created "${_file}")
endforeach()
