package com.ads.agropay.console.tags.util;

import jakarta.servlet.jsp.JspException;
import jakarta.servlet.jsp.tagext.TagSupport;
import java.text.SimpleDateFormat;
import java.util.Calendar;
import java.util.Date;
import java.util.GregorianCalendar;
import java.util.Locale;

public class DateTimeTag extends TagSupport {

    private String id;
    private String format;
    private String offset;
    private Date value;
    private Locale locale;

    public DateTimeTag() {
        id = null;
        format = null;
        offset = null;
        value = null;
        locale = null;
    }

    private GregorianCalendar adjustTime(GregorianCalendar gregoriancalendar) {
        if (offset != null) {
            int j;
            try {
                if (offset.startsWith("+"))
                    j = Integer.parseInt(offset.substring(1));
                else
                    j = Integer.parseInt(offset);
            } catch (Exception _ex) {
                return gregoriancalendar;
            }
            int i = gregoriancalendar.get(15) / 0x36ee80;
            if (i != j)
                gregoriancalendar.add(10, j - i);
        }
        return gregoriancalendar;
    }

    public final int doEndTag()
            throws JspException {
        GregorianCalendar gregoriancalendar;
        if (value == null) {
            gregoriancalendar = new GregorianCalendar();
        } else {
            Calendar calendar = Calendar.getInstance();
            calendar.setTime(value);
            gregoriancalendar = (GregorianCalendar) calendar;
        }
        gregoriancalendar = adjustTime(gregoriancalendar);
        String s;
        if (format == null) {
            s = String.valueOf(gregoriancalendar.getTime().getTime());
        } else {
            SimpleDateFormat simpledateformat;
            if (locale == null)
                simpledateformat = new SimpleDateFormat(format);
            else
                simpledateformat = new SimpleDateFormat(format, locale);
            s = simpledateformat.format(gregoriancalendar.getTime());
        }
        if (id == null)
            try {
                super.pageContext.getOut().write(s);
            } catch (Exception exception) {
                throw new JspException("Could not write date/time: " + exception.getMessage());
            }
        else
            super.pageContext.setAttribute(id, s, 1);
        return 6;
    }

    public String getFormat() {
        return format;
    }

    public String getId() {
        return id;
    }

    public Locale getLocale() {
        return locale;
    }

    public String getOffset() {
        return offset;
    }

    public Date getValue() {
        return value;
    }

    public void release() {
        id = null;
        format = null;
        offset = null;
        locale = null;
        value = null;
    }

    public void setFormat(String s) {
        format = s;
    }

    public void setId(String s) {
        id = s;
    }

    public void setLocale(Locale locale1) {
        locale = locale1;
    }

    public void setOffset(String s) {
        offset = s;
    }

    public void setValue(Date date) {
        value = date;
    }
}