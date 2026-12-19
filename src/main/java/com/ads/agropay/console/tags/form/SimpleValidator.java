package com.ads.agropay.console.tags.form;

import java.io.IOException;
import java.io.Writer;

public class SimpleValidator extends Validator {

    public SimpleValidator() {
    }

    public boolean emitJavaScript(Writer out, boolean emitCommon)
            throws IOException {
        boolean codeEmitted = false;
        if (!emitCommon) {
            if (getBooleanParam("required")) {
                out.write("   if (theForm.elements['" + getFieldName() + "'].value.length == 0)\n");
                out.write("   {\n");
                emitJavaScriptFailCode(out);
                out.write("   }\n");
                codeEmitted = true;
            }
            String len = getStringParam("minlength", null);
            if (len != null) {
                if (codeEmitted)
                    out.write("   else\n");
                out.write("   if ((theForm.elements['" + getFieldName() + "'].value.length < " + len + ") && (theForm." + getFieldName() + ".value.length != 0))\n");
                out.write("   {\n");
                emitJavaScriptFailCode(out);
                out.write("   }\n");
                codeEmitted = true;
            }
            len = getStringParam("maxlength", null);
            if (len != null) {
                if (codeEmitted)
                    out.write("   else\n");
                out.write("   if (theForm.elements['" + getFieldName() + "'].value.length > " + len + ")\n");
                out.write("   {\n");
                emitJavaScriptFailCode(out);
                out.write("   }\n");
                codeEmitted = true;
            }
        }
        return codeEmitted;
    }

    protected void emitJavaScriptFailCode(Writer out)
            throws IOException {
        out.write("         if (ok)\n");
        out.write("         {\n");
        out.write("            if (theForm.elements['" + getFieldName() + "'].visible == true)\n");
        out.write("               theForm.elements['" + getFieldName() + "'].focus();\n");
        out.write("         }");
        out.write("         ok = false;\n");
        out.write("         msg = msg + \"" + getMessage() + "\\n\";\n");
    }

    public boolean validate(String value) {
        if (paramExists("required") && getBooleanParam("required")) {
            if (value == null)
                return false;
            if (value.trim().length() == 0)
                return false;
        }
        if (paramExists("minlength")) {
            int len = getIntParam("minlength", 0);
            if (value == null)
                return false;
            if (value.trim().length() < len)
                return false;
        }
        if (paramExists("maxlength")) {
            int len = getIntParam("maxlength", 0);
            if (value == null)
                return false;
            if (value.trim().length() > len)
                return false;
        }
        return true;
    }
}