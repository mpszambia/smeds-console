package com.ads.agropay.console.tags.form;

import jakarta.servlet.http.HttpServletRequest;
import java.io.IOException;
import java.io.Writer;
import java.lang.reflect.Constructor;
import java.lang.reflect.InvocationTargetException;
import java.util.Enumeration;
import java.util.Hashtable;
import java.util.StringTokenizer;

public abstract class Validator {

    public Validator() {
        params = new Hashtable();
        fieldName = "";
    }

    public void afterEmitJavaScript(Writer out)
            throws IOException {
        if (paramExists("validateIF")) {
            String script = getStringParam("validateIF", "");
            if (script.length() > 0)
                out.write("\t}\n");
        }
    }

    public void beforeEmitJavaScript(Writer out)
            throws IOException {
        if (paramExists("validateIF")) {
            String script = getStringParam("validateIF", "");
            if (script.length() > 0)
                out.write("\tif ( " + script + ") {\n");
        }
    }

    public abstract boolean emitJavaScript(Writer writer, boolean flag)
            throws IOException;

    public static Validator fromString(String text) {
        Validator validator = null;
        StringTokenizer st = new StringTokenizer(text, "|");
        if (st.countTokens() < 2)
            throw new IllegalArgumentException("Invalid number of tokens in from String argument");
        String className = st.nextToken();
        Class[] none = null;
        Object nothing = null;
        try {
            Class theClass = Class.forName(className);
            Constructor constructor = theClass.getConstructor(none);
            validator = (Validator) constructor.newInstance(nothing);
        } catch (ClassNotFoundException e) {
            throw new IllegalArgumentException("Validator class not found! " + e.getMessage());
        } catch (NoSuchMethodException e) {
            throw new IllegalArgumentException("No constructor found for validator " + e.getMessage());
        } catch (InstantiationException e) {
            throw new IllegalArgumentException("Could not instantiate validator " + e.getMessage());
        } catch (IllegalAccessException e) {
            throw new IllegalArgumentException("Illegal access to validator " + e.getMessage());
        } catch (InvocationTargetException e) {
            throw new IllegalArgumentException("InvocationTargetException for validator " + e.getMessage());
        }
        validator.setFieldName(st.nextToken());
        String param;
        String value;
        for (; st.hasMoreTokens(); validator.setParam(param, value)) {
            String paramAndValue = st.nextToken();
            int n = paramAndValue.indexOf('=');
            if (n == -1)
                throw new IllegalArgumentException("parameter is not valid: " + paramAndValue);
            param = paramAndValue.substring(0, n);
            value = paramAndValue.substring(n + 1);
        }

        return validator;
    }

    public boolean getBooleanParam(String param) {
        String value = getStringParam(param, "false");
        if (value.equalsIgnoreCase("true"))
            return true;
        if (value.equalsIgnoreCase("yes"))
            return true;
        if (value.equalsIgnoreCase("1"))
            return true;
        return value.equalsIgnoreCase("Y");
    }

    public double getDoubleParam(String param, double defaultValue) {
        String value = getStringParam(param, null);
        if (value != null)
            try {
                return Double.parseDouble(value);
            } catch (NumberFormatException _ex) {
                throw new IllegalArgumentException("Param " + param + " is not a valid float.");
            }
        else
            return defaultValue;
    }

    public String getFieldName() {
        return fieldName;
    }

    public float getFloatParam(String param, float defaultValue) {
        String value = getStringParam(param, null);
        if (value != null)
            try {
                return Float.parseFloat(value);
            } catch (NumberFormatException _ex) {
                throw new IllegalArgumentException("Param " + param + " is not a valid float.");
            }
        else
            return defaultValue;
    }

    public int getIntParam(String param, int defaultValue) {
        String value = getStringParam(param, null);
        if (value != null)
            try {
                return Integer.parseInt(value);
            } catch (NumberFormatException _ex) {
                throw new IllegalArgumentException("Param " + param + " is not an integer.");
            }
        else
            return defaultValue;
    }

    public long getLongParam(String param, long defaultValue) {
        String value = getStringParam(param, null);
        if (value != null)
            try {
                return Long.parseLong(value);
            } catch (NumberFormatException _ex) {
                throw new IllegalArgumentException("Param " + param + " is not an long.");
            }
        else
            return defaultValue;
    }

    public String getMessage() {
        return getStringParam("message", getFieldName() + " is not valid.");
    }

    public Object getParam(String param) {
        return params.get(param);
    }

    public String getStringParam(String param, String defaultValue) {
        Object o = getParam(param);
        if (o == null)
            o = defaultValue;
        if (o == null)
            return null;
        else
            return o.toString();
    }

    public boolean paramExists(String param) {
        return params.get(param) != null;
    }

    public void setFieldName(String fieldName) {
        this.fieldName = fieldName;
    }

    public void setParam(String param, Object value) {
        params.put(param, value);
    }

    public String toString() {
        StringBuffer buffer = new StringBuffer();
        buffer.append(getClass().getName());
        buffer.append("|");
        buffer.append(getFieldName());
        String key;
        for (Enumeration keys = params.keys(); keys.hasMoreElements(); buffer.append(params.get(key).toString())) {
            key = (String) keys.nextElement();
            buffer.append("|");
            buffer.append(key);
            buffer.append("=");
        }

        return buffer.toString();
    }

    public abstract boolean validate(String s);

    public boolean validate(HttpServletRequest request) {
        return validate(request.getParameter(getFieldName()));
    }

    protected Hashtable params;
    protected String fieldName;
}