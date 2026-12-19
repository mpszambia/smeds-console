package com.ads.agropay.console.api;

import java.math.BigDecimal;
import java.time.LocalDateTime;

/** Value conversions and shared SQL fragments for the console API's JDBC reads. */
final class Sql {

    private Sql() {
    }

    /**
     * When a retail sale happened. The POS often leaves transactionDate empty and records the time in
     * endTime, startTime or creationTime instead. Use with the alias {@code rt}.
     */
    static final String SALE_TIME = "COALESCE(rt.transactionDate, rt.endTime, rt.startTime, rt.creationTime)";

    static String str(Object o) {
        return o == null ? null : o.toString();
    }

    static BigDecimal dec(Object o) {
        if (o == null) return BigDecimal.ZERO;
        return o instanceof BigDecimal b ? b : new BigDecimal(o.toString());
    }

    static long num(Object o) {
        if (o instanceof Number n) return n.longValue();
        if (o instanceof Boolean b) return b ? 1 : 0;
        return 0L;
    }

    static boolean bool(Object o) {
        if (o instanceof Boolean b) return b;
        if (o instanceof Number n) return n.intValue() != 0;
        return o != null && ("1".equals(o.toString()) || "true".equalsIgnoreCase(o.toString()));
    }

    static LocalDateTime time(Object o) {
        if (o instanceof java.sql.Timestamp ts) return ts.toLocalDateTime();
        if (o instanceof LocalDateTime t) return t;
        if (o instanceof java.sql.Date d) return d.toLocalDate().atStartOfDay();
        if (o instanceof java.util.Date d) return new java.sql.Timestamp(d.getTime()).toLocalDateTime();
        if (o instanceof java.time.LocalDate d) return d.atStartOfDay();
        if (o instanceof java.time.OffsetDateTime d) return d.toLocalDateTime();
        // COALESCE over columns of different types comes back as text, e.g. "2018-12-14 12:58:11.549".
        if (o != null) {
            try {
                return java.sql.Timestamp.valueOf(o.toString().trim()).toLocalDateTime();
            } catch (IllegalArgumentException e) {
                return null;
            }
        }
        return null;
    }
}
