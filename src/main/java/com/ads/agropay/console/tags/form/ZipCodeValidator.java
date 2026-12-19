package com.ads.agropay.console.tags.form;

import java.io.IOException;
import java.io.Writer;

public class ZipCodeValidator extends SimpleValidator {

    public ZipCodeValidator() {
    }

    public boolean emitJavaScript(Writer out, boolean emitCommon)
            throws IOException {
        boolean codeEmitted = super.emitJavaScript(out, emitCommon);
        if (emitCommon) {
            out.write("function validateZipCode( aValue ) {\n");
            out.write("\tif ( aValue.length == 0 ) return true;\n");
            out.write("\tvar count = 0, j; var ch;\n");
            out.write("\tfor ( var i = 0; i < aValue.length; i++ ) {\n");
            out.write("\t\tch = aValue.charAt(i);\n");
            out.write("\t\tj = \" -0123456789\".indexOf(ch);\n");
            out.write("\t\tif ( j == -1 ) return false;\n");
            out.write("\t\tif ( j < 2 && i != 5 ) return false;\n");
            out.write("\t\tif ( j >= 2 ) count++;\n");
            out.write("\t}\n");
            out.write("\treturn (count == 5 || count == 9);\n");
            out.write("}\n");
        } else {
            if (codeEmitted)
                out.write("\telse {\n");
            out.write("\t\tif (!validateZipCode(theForm.elements['" + getFieldName() + "'].value ) ) {\n");
            emitJavaScriptFailCode(out);
            out.write("\t\t}\n");
            if (codeEmitted)
                out.write("\t}\n");
        }
        return true;
    }

    public boolean validate(String aValue) {
        if (!super.validate(aValue))
            return false;
        if (aValue == null)
            return true;
        int count = 0;
        for (int i = 0; i < aValue.length(); i++) {
            char ch = aValue.charAt(i);
            int j = " -0123456789".indexOf(ch);
            if (j == -1)
                return false;
            if (j < 2 && i != 5)
                return false;
            if (j >= 2)
                count++;
        }

        return count == 5 || count == 9;
    }
}