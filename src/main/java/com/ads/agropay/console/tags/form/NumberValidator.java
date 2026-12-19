package com.ads.agropay.console.tags.form;

import java.io.IOException;
import java.io.Writer;

public class NumberValidator extends SimpleValidator {

    public NumberValidator() {
    }

    public boolean emitJavaScript(Writer out, boolean emitCommon)
            throws IOException {
        boolean codeEmitted = super.emitJavaScript(out, emitCommon);
        if (emitCommon) {
            out.write("function validateNumber( aValue ) {\n");
            out.write("\tif ( aValue.length == 0 ) return true;\n");
            out.write("\tj = 0; k = 0;\n");
            out.write("\tfor ( i = 0; i < aValue.length; i++ ) {\n");
            out.write("\t\tn = \"+-.0123456789\".indexOf( aValue.charAt(i) );\n");
            out.write("\t\tif ( n == -1) return false;\n");
            out.write("\t\tif ( n < 2 && i != 0 ) return false;\n");
            out.write("\t\tif ( n == 2 ) j++;\n");
            out.write("\t\tif ( j > 1 ) return false;\n");
            out.write("\t\tif ( n > 2 ) k++;\n");
            out.write("\t\t}\n");
            out.write("\treturn (k > 0);\n");
            out.write("}\n");
        } else {
            if (codeEmitted)
                out.write("\telse {\n");
            out.write("\t\tif ( !validateNumber( theForm.elements['" + getFieldName() + "'].value ) ) {\n");
            emitJavaScriptFailCode(out);
            out.write("\t\t}\n");
            if (paramExists("min")) {
                out.write("\t\telse if ( theForm.elements['" + getFieldName() + "'].value < " + getFloatParam("min", 0.0F) + " ) {\n");
                emitJavaScriptFailCode(out);
                out.write("\t\t}\n");
            }
            if (paramExists("max")) {
                out.write("\t\telse if ( theForm.elements['" + getFieldName() + "'].value > " + getFloatParam("max", 0.0F) + " ) {\n");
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
            return validate(Double.parseDouble(value));
        } catch (NumberFormatException _ex) {
            return false;
        }
    }

    public boolean validate(double value) {
        if (paramExists("min")) {
            double min = getDoubleParam("min", 0.0D);
            if (value < min)
                return false;
        }
        if (paramExists("max")) {
            double max = getDoubleParam("max", 0.0D);
            if (value > max)
                return false;
        }
        return true;
    }
}