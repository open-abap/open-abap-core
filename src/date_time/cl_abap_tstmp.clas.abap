CLASS cl_abap_tstmp DEFINITION PUBLIC.
  PUBLIC SECTION.
    TYPES operation_mode TYPE c LENGTH 1.
    CONSTANTS:
      op_mode_next TYPE operation_mode VALUE 'N',
      op_mode_before TYPE operation_mode VALUE 'B',
      op_mode_wallclock TYPE operation_mode VALUE 'W'.

    CLASS-METHODS subtract
      IMPORTING
        tstmp1        TYPE p
        tstmp2        TYPE p
      RETURNING
        VALUE(r_secs) TYPE tzntstmpl
      RAISING
        cx_parameter_invalid_range
        cx_parameter_invalid_type.

    CLASS-METHODS add
      IMPORTING
        tstmp          TYPE p
        secs           TYPE numeric
      RETURNING
        VALUE(r_tstmp) TYPE tzntstmpl.

    CLASS-METHODS subtractsecs
      IMPORTING
        tstmp          TYPE p
        secs           TYPE numeric
      RETURNING
        VALUE(r_tstmp) TYPE tzntstmpl.

    CLASS-METHODS td_add
      IMPORTING
        date     TYPE d
        time     TYPE t
        secs     TYPE numeric
      EXPORTING
        res_date TYPE d
        res_time TYPE t.

    CLASS-METHODS move
      IMPORTING
        tstmp_src TYPE p
      EXPORTING
        tstmp_tgt TYPE p.

    CLASS-METHODS systemtstmp_syst2utc
      IMPORTING
        syst_date TYPE d
        syst_time TYPE t
      EXPORTING
        utc_tstmp TYPE timestamp
      RAISING
        cx_parameter_invalid_range.

    CLASS-METHODS move_to_short
      IMPORTING
        tstmp_src        TYPE tzntstmpl
      RETURNING
        VALUE(tstmp_out) TYPE tzntstmps
      RAISING
        cx_parameter_invalid_type
        cx_parameter_invalid_range.

    CLASS-METHODS move_to_short_trunc
      IMPORTING
        tstmp_src        TYPE tzntstmpl
      RETURNING
        VALUE(tstmp_out) TYPE tzntstmps
      RAISING
        cx_parameter_invalid_type
        cx_parameter_invalid_range.

    CLASS-METHODS td_subtract
      IMPORTING
        date1    TYPE d
        time1    TYPE t
        date2    TYPE d
        time2    TYPE t
      EXPORTING
        res_secs TYPE numeric
      RAISING
        cx_parameter_invalid_type
        cx_parameter_invalid_range.

    CLASS-METHODS systemtstmp_utc2syst
      IMPORTING
        utc_tstmp TYPE timestamp
      EXPORTING
        syst_date TYPE d
        syst_time TYPE t
      RAISING
        cx_parameter_invalid_range.

    CLASS-METHODS utclong2tstmp_short
      IMPORTING
        utclong          TYPE utclong
      RETURNING
        VALUE(timestamp) TYPE timestamp
      RAISING
        cx_sy_conversion_no_date_time.

    CLASS-METHODS make_valid_time
      IMPORTING
        date_in    TYPE d
        time_in    TYPE t
        time_zone  TYPE timezone
        mode       TYPE operation_mode DEFAULT op_mode_wallclock
      EXPORTING
        date_valid TYPE d
        time_valid TYPE t
      RAISING
        cx_parameter_invalid_range
        cx_tstmp_internal_error.

    CLASS-METHODS tstmp2utclong
      IMPORTING
        timestamp      TYPE p
      RETURNING
        VALUE(utclong) TYPE utclong
      RAISING
        cx_parameter_invalid_type
        cx_sy_conversion_no_date_time.

    CLASS-METHODS get_system_timezone
      RETURNING
        VALUE(system_timezone) TYPE tznzone.
ENDCLASS.

CLASS cl_abap_tstmp IMPLEMENTATION.

  METHOD utclong2tstmp_short.
    DATA lv_date TYPE d.
    DATA lv_time TYPE t.

    IF utclong IS INITIAL.
      RAISE EXCEPTION TYPE cx_sy_conversion_no_date_time.
    ENDIF.

    CONVERT UTCLONG utclong INTO DATE lv_date TIME lv_time TIME ZONE 'UTC'.
    CONVERT DATE lv_date TIME lv_time INTO TIME STAMP timestamp TIME ZONE 'UTC'.
  ENDMETHOD.

  METHOD td_add.
    DATA td TYPE timestamp.

    CONVERT DATE date TIME time INTO TIME STAMP td.

    td = add(
      tstmp = td
      secs  = secs ).

    CONVERT TIME STAMP td INTO DATE res_date TIME res_time.

  ENDMETHOD.

  METHOD systemtstmp_utc2syst.
    DATA lv_timestamp TYPE n LENGTH 14.
    DATA lv_date TYPE d.
    DATA lv_time TYPE t.
    DATA lv_year TYPE i.
    DATA lv_month TYPE i.
    DATA lv_days TYPE i.

    IF utc_tstmp < 10101000000 OR utc_tstmp > 99991231235959.
      RAISE EXCEPTION TYPE cx_parameter_invalid_range.
    ENDIF.

    lv_timestamp = utc_tstmp.
    lv_date = lv_timestamp(8).
    lv_time = lv_timestamp+8(6).
    lv_year = lv_date(4).
    lv_month = lv_date+4(2).

    CASE lv_month.
      WHEN 1 OR 3 OR 5 OR 7 OR 8 OR 10 OR 12.
        lv_days = 31.
      WHEN 4 OR 6 OR 9 OR 11.
        lv_days = 30.
      WHEN 2.
        lv_days = 28.
        IF lv_year MOD 400 = 0 OR ( lv_year MOD 4 = 0 AND lv_year MOD 100 <> 0 ).
          lv_days = 29.
        ENDIF.
      WHEN OTHERS.
        RAISE EXCEPTION TYPE cx_parameter_invalid_range.
    ENDCASE.

    IF lv_date+6(2) < 1 OR lv_date+6(2) > lv_days
        OR lv_time(2) > 23 OR lv_time+2(2) > 59 OR lv_time+4(2) > 59.
      RAISE EXCEPTION TYPE cx_parameter_invalid_range.
    ENDIF.

* system timezone is always UTC for open-abap
    syst_date = lv_date.
    syst_time = lv_time.
  ENDMETHOD.

  METHOD move.
    DATA lv_decimals TYPE i.
    DATA lv_whole    TYPE timestamp.

    tstmp_tgt = tstmp_src.
    DESCRIBE FIELD tstmp_tgt DECIMALS lv_decimals.
    IF lv_decimals = 0 AND tstmp_tgt MOD 100 = 60.
* Packed rounding carried into the next minute. Advance from the last valid second.
      lv_whole = tstmp_tgt - 1.
      tstmp_tgt = add( tstmp = lv_whole
                       secs  = 1 ).
    ENDIF.
  ENDMETHOD.

  METHOD systemtstmp_syst2utc.
* system timezone is always UTC for open-abap, so no conversion needed
    IF syst_date IS INITIAL.
      RAISE EXCEPTION TYPE cx_parameter_invalid_range.
    ENDIF.

    CONVERT DATE syst_date TIME syst_time INTO TIME STAMP utc_tstmp.
  ENDMETHOD.

  METHOD subtract.
* the whole seconds through Date, the fractions (up to 7 digits) as packed
* numbers below one - a 21 digit timestamp must not pass through a double
    DATA str      TYPE string.
    DATA lv_frac  TYPE string.
    DATA lv_part1 TYPE p LENGTH 16 DECIMALS 7.
    DATA lv_part2 TYPE p LENGTH 16 DECIMALS 7.
    DATA lv_secs  TYPE p LENGTH 16 DECIMALS 0.
    DATA lv_min   TYPE p LENGTH 16 DECIMALS 7 VALUE '10101000000'.

* timestamps before 0001-01-01, including the initial one, are invalid
    IF tstmp1 < lv_min OR tstmp2 < lv_min.
      RAISE EXCEPTION TYPE cx_parameter_invalid_range.
    ENDIF.

    str = |{ tstmp1 TIMESTAMP = ISO }|.
    IF str CA ','.
      SPLIT str AT ',' INTO str lv_frac.
      IF lv_frac CO '0123456789'.
        lv_part1 = |0.{ lv_frac }|.
      ENDIF.
    ENDIF.
    WRITE '@KERNEL let t1 = Date.parse(str.get() + "Z");'.
    str = |{ tstmp2 TIMESTAMP = ISO }|.
    IF str CA ','.
      SPLIT str AT ',' INTO str lv_frac.
      IF lv_frac CO '0123456789'.
        lv_part2 = |0.{ lv_frac }|.
      ENDIF.
    ENDIF.
    WRITE '@KERNEL let t2 = Date.parse(str.get() + "Z");'.
    WRITE '@KERNEL lv_secs.set(Math.round((t1 - t2) / 1000));'.
    r_secs = lv_secs + lv_part1 - lv_part2.
  ENDMETHOD.

  METHOD add.
* the whole seconds through Date, the fraction as text: a 21 digit
* timestamp must not pass through a double
    DATA str       TYPE string.
    DATA lv_frac   TYPE string.
    DATA lv_digits TYPE string.
    DATA lv_part   TYPE p LENGTH 16 DECIMALS 7.
    DATA lv_whole  TYPE p LENGTH 16 DECIMALS 0.

    str = |{ tstmp TIMESTAMP = ISO }|.
    IF str CA ','.
      SPLIT str AT ',' INTO str lv_frac.
      IF lv_frac CO '0123456789'.
        lv_part = |0.{ lv_frac }|.
      ENDIF.
    ENDIF.
    lv_part = lv_part + secs.
    lv_whole = floor( lv_part ).
    lv_part = lv_part - lv_whole.

    WRITE '@KERNEL let t1 = new Date(Date.parse(str.get() + "Z"));'.
    WRITE '@KERNEL t1.setUTCSeconds(t1.getUTCSeconds() + Number(lv_whole.get()));'.
    WRITE '@KERNEL lv_digits.set(t1.toISOString().slice(0, 19).replace(/-/g, "").replace(/:/g, "").replace("T", ""));'.

    lv_frac = |{ lv_part }|.
    SPLIT lv_frac AT '.' INTO str lv_frac.
    r_tstmp = |{ lv_digits }.{ lv_frac }|.
  ENDMETHOD.

  METHOD subtractsecs.
    DATA lv_secs TYPE p LENGTH 16 DECIMALS 7.
    lv_secs = secs * -1.
    r_tstmp = add(
      tstmp = tstmp
      secs  = lv_secs ).
  ENDMETHOD.

  METHOD move_to_short.
    move(
      EXPORTING
        tstmp_src = tstmp_src
      IMPORTING
        tstmp_tgt = tstmp_out ).
  ENDMETHOD.

  METHOD move_to_short_trunc.
* drops the fractional seconds instead of rounding
    tstmp_out = trunc( tstmp_src ).
  ENDMETHOD.

  METHOD td_subtract.
    DATA lv_stamp1 TYPE timestamp.
    DATA lv_stamp2 TYPE timestamp.

    CONVERT DATE date1 TIME time1 INTO TIME STAMP lv_stamp1.
    CONVERT DATE date2 TIME time2 INTO TIME STAMP lv_stamp2.

    res_secs = subtract(
      tstmp1 = lv_stamp1
      tstmp2 = lv_stamp2 ).
  ENDMETHOD.

  METHOD make_valid_time.
    DATA lv_out TYPE string.

*   --- SAP timezone to IANA mapping ---
    WRITE '@KERNEL const SAP_IANA={"UTC":"UTC","CET":"Europe/Berlin","WET":"Europe/London","EET":"Europe/Helsinki","MSK":"Europe/Moscow","EST":"America/New_York","CST":"America/Chicago","MST":"America/Denver","PST":"America/Los_Angeles","JST":"Asia/Tokyo","AEST":"Australia/Sydney","IST":"Asia/Kolkata","GST":"Asia/Dubai"};'.
    WRITE '@KERNEL const zone=SAP_IANA[time_zone.get().trim()]||time_zone.get().trim()||"UTC";'.
    WRITE '@KERNEL const d=date_in.get(),t=time_in.get(),input=d+t;'.

*   --- Cached Intl formatter (reused by every fmt() call) ---
    WRITE '@KERNEL const fmtr=new Intl.DateTimeFormat("sv",{timeZone:zone,year:"numeric",month:"2-digit",day:"2-digit",hour:"2-digit",minute:"2-digit",second:"2-digit",hour12:false});'.

*   --- Format a UTC-ms value as "YYYYMMDDHHMMSS" in the target zone ---
    WRITE '@KERNEL const fmt=ms=>fmtr.format(new Date(ms)).replace(/[^0-9]/g,"");'.

*   --- Parse "YYYYMMDDHHMMSS" digits into UTC milliseconds ---
    WRITE '@KERNEL const toMs=s=>Date.UTC(+s.slice(0,4),+s.slice(4,6)-1,+s.slice(6,8),+s.slice(8,10),+s.slice(10,12),+s.slice(12,14));'.

*   --- Timezone offset (ms) at a UTC instant, like getTimezoneOffset() but for any zone ---
    WRITE '@KERNEL const off=ms=>toMs(fmt(ms))-ms;'.

*   --- Convert local time string to UTC ms (two-step refinement for DST accuracy) ---
    WRITE '@KERNEL const toUTC=s=>{const ms=toMs(s);return ms-off(ms-off(ms));};'.

*   --- Round-trip check: does this local time actually exist in the zone? ---
    WRITE '@KERNEL const isValid=s=>fmt(toUTC(s))===s;'.

*   --- Add n seconds to a local-time digit string (pure arithmetic) ---
    WRITE '@KERNEL const addSecs=(s,n)=>{const dt=new Date(toMs(s)+n*1000);return String(dt.getUTCFullYear()).padStart(4,"0")+String(dt.getUTCMonth()+1).padStart(2,"0")+String(dt.getUTCDate()).padStart(2,"0")+String(dt.getUTCHours()).padStart(2,"0")+String(dt.getUTCMinutes()).padStart(2,"0")+String(dt.getUTCSeconds()).padStart(2,"0");};'.

    WRITE '@KERNEL let outDate=d,outTime=t;'.
    WRITE '@KERNEL if(!isValid(input)){'.
    WRITE '@KERNEL   const mv=mode.get().trim();'.
    WRITE '@KERNEL   if(mv==="W"){'.
*   --- Wallclock: use the offset from 24 h earlier (safely before the DST change) ---
    WRITE '@KERNEL     const ms=toMs(input),local=fmt(ms-off(ms-86400000));'.
    WRITE '@KERNEL     outDate=local.slice(0,8);outTime=local.slice(8,14);'.
    WRITE '@KERNEL   }else{'.
*   --- Before / Next: walk local time second-by-second until we hit a valid time ---
    WRITE '@KERNEL     const step=mv==="B"?-1:1;let loc=input;'.
    WRITE '@KERNEL     for(let i=0;i<7200;i++){loc=addSecs(loc,step);if(isValid(loc)){outDate=loc.slice(0,8);outTime=loc.slice(8,14);break;}}'.
    WRITE '@KERNEL   }'.
    WRITE '@KERNEL }'.
    WRITE '@KERNEL lv_out.set(outDate+outTime);'.

    date_valid = lv_out(8).
    time_valid = lv_out+8(6).
  ENDMETHOD.

  METHOD tstmp2utclong.
* Keep the packed fraction out of JavaScript Number and Date.
    WRITE '@KERNEL const [str, fraction] = timestamp.toFixed(7).split(".");'.
    WRITE '@KERNEL if (str.length < 14) throw new Error("CX_SY_CONVERSION_NO_DATE_TIME");'.
    WRITE '@KERNEL const iso = str.slice(0,4) + "-" + str.slice(4,6) + "-" + str.slice(6,8) + "T" +'.
    WRITE '@KERNEL              str.slice(8,10) + ":" + str.slice(10,12) + ":" + str.slice(12,14) + "Z";'.
    WRITE '@KERNEL const d = new Date(iso);'.
    WRITE '@KERNEL utclong.value = d.toISOString().slice(0, 19) + "." + fraction;'.
  ENDMETHOD.

  METHOD get_system_timezone.
* system timezone is always UTC for open-abap
    system_timezone = 'UTC'.
  ENDMETHOD.
ENDCLASS.
