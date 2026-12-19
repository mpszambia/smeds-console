package com.ads.agropay.console.tags.form;

import jakarta.servlet.http.HttpServletRequest;
import java.io.IOException;
import java.io.Writer;

public class ChoiceValidator extends Validator {

    public ChoiceValidator() {
    }

    public boolean emitJavaScript(Writer out, boolean emitCommon)
            throws IOException {
        boolean codeEmitted = false;
        if (emitCommon) {
            out.write("function choiceCountSelected(aCtrl)\n");
            out.write("{\n");
            out.write("   if (aCtrl.length == null)\n");
            out.write("   {\n");
            out.write("      return (aCtrl.checked || aCtrl.selected) ? 1 : 0;\n");
            out.write("   }\n");
            out.write("   else \n");
            out.write("   {\n");
            out.write("      var count = 0;\n");
            out.write("      for (var i = 0; i < aCtrl.length; i++)\n");
            out.write("         count += ((aCtrl[i].checked || aCtrl[i].selected) ? 1 : 0);\n");
            out.write("      return count;\n");
            out.write("   }\n");
            out.write("}\n");
            out.write("function choiceIsSelected(aCtrl, aValue)\n");
            out.write("{\n");
            out.write("   if (aCtrl.length == null)\n");
            out.write("   {\n");
            out.write("       return (aCtrl.value == aValue);\n");
            out.write("   }\n");
            out.write("   else\n");
            out.write("   {\n");
            out.write("      for (var i = 0; i < aCtrl.length; i++)\n");
            out.write("      {\n");
            out.write("         if ((aCtrl[i].value == aValue) && (aCtrl[i].checked || aCtrl[i].selected))\n");
            out.write("         {\n");
            out.write("            return true;\n");
            out.write("         }\n");
            out.write("      }\n");
            out.write("      return false;\n");
            out.write("   }\n");
            out.write("}\n");
            codeEmitted = true;
        } else {
            String min = getStringParam("min", null);
            if (min != null) {
                if (codeEmitted) {
                    out.write("   else\n");
                }
                out.write("   if (choiceCountSelected(theForm." + getFieldName() + ") < " + min + " ) ");
                out.write("   {\n");
                emitJavaScriptFailCode(out);
                out.write("   }\n");
                codeEmitted = true;
            }
            String max = getStringParam("max", null);
            if (max != null) {
                if (codeEmitted) {
                    out.write("   else\n");
                }
                out.write("   if (choiceCountSelected(theForm." + getFieldName() + ") > " + max + " )\n");
                out.write("   {\n");
                emitJavaScriptFailCode(out);
                out.write("   }\n");
                codeEmitted = true;
            }
            String not = getStringParam("not", null);
            if (not != null) {
                if (codeEmitted) {
                    out.write("   else\n");
                }
                out.write("   if (choiceIsSelected(theForm." + getFieldName() + ",\"" + not + "\" ))\n");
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
        out.write("         ok = false;\n");
        out.write("         msg = msg + \"" + getMessage() + "\\n\";\n");
    }

    public boolean validate(String value) {
        return true;
    }

    public boolean validate(HttpServletRequest request) {
        String params[] = request.getParameterValues(getFieldName());
        int min = getIntParam("min", 0);
        if (min > 0 && params.length < min) {
            return false;
        }
        int max = getIntParam("max", 0);
        if (max > 0 && params.length > max) {
            return false;
        }
        String not = getStringParam("not", null);
        if (not != null) {
            for (int i = 0; i < params.length; i++) {
                if (not.equalsIgnoreCase(params[i])) {
                    return false;
                }
            }
        }
        return true;
    }
}