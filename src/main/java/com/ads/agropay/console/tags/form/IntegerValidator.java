package com.ads.agropay.console.tags.form;

import java.io.IOException;
import java.io.Writer;

public class IntegerValidator extends SimpleValidator {

    public IntegerValidator() {
    }

    public boolean emitJavaScript(Writer out, boolean emitCommon)
            throws IOException {
        boolean codeEmitted = super.emitJavaScript(out, emitCommon);
        if (emitCommon) {
            out.write("function validateInteger( aValue ) {\n");
            out.write("\tif ( aValue.length == 0 ) return true;\n");
            out.write("\tj = 0;\n");
            out.write("\tfor ( i = 0; i < aValue.length; i++ ) {\n");
            out.write("\t\tn = \"+-0123456789\".indexOf( aValue.charAt(i) );\n");
            out.write("\t\tif ( n == -1) return false;\n");
            out.write("\t\tif ( n < 2 && i != 0 ) return false;\n");
            out.write("\t\tif ( n > 2 ) j++;\n");
            out.write("\t\t}\n");
            out.write("\treturn (j > 0);\n");
            out.write("}\n");
        } else {
            if (codeEmitted)
                out.write("\telse {\n");
            out.write("\t\tif ( !validateInteger( theForm.elements['" + getFieldName() + "'].value ) ) {\n");
            emitJavaScriptFailCode(out);
            out.write("\t\t}\n");
            if (paramExists("min")) {
                out.write("\t\telse if ( theForm.elements['" + getFieldName() + "'].value < " + getIntParam("min", 0) + " ) {\n");
                emitJavaScriptFailCode(out);
                out.write("\t\t}\n");
            }
            if (paramExists("max")) {
                out.write("\t\telse if ( theForm.elements['" + getFieldName() + "'].value > " + getIntParam("max", 0) + " ) {\n");
                emitJavaScriptFailCode(out);
                out.write("\t\t}\n");
            }
            if (codeEmitted)
                out.write("\t}\n");
        }
        return true;
    }

    public boolean validate(String value) {
        if (!super.validate(value))
            return false;
        try {
            return validate(Integer.parseInt(value));
        } catch (NumberFormatException _ex) {
            return false;
        }
    }

    public boolean validate(int value) {
        if (paramExists("min")) {
            double min = getIntParam("min", 0);
            if ((double) value < min)
                return false;
        }
        if (paramExists("max")) {
            double max = getIntParam("max", 0);
            if ((double) value > max)
                return false;
        }
        return true;
    }
}