package com.ads.agropay.console.tags.form;

import java.io.IOException;
import java.io.Writer;

public class EmailValidator extends SimpleValidator {

    public EmailValidator() {
    }

    public boolean emitJavaScript(Writer out, boolean emitCommon)
            throws IOException {
        boolean codeEmitted = super.emitJavaScript(out, emitCommon);
        if (emitCommon) {
            out.write("function validateEmail( emailAddress ) {\n");
            out.write("\tif ( emailAddress.length == 0 ) return true;\n");
            out.write("\tif ( emailAddress.indexOf('@') == -1 ) return false;\n");
            out.write("\tif ( emailAddress.indexOf('.') == -1 ) return false;\n");
            out.write("\tif ( emailAddress.indexOf(' ') != -1 ) return false;\n");
            out.write("\treturn true;\n");
            out.write("}\n");
        } else {
            if (codeEmitted) {
                out.write("\telse {\n");
            }
            out.write("\t\tif ( !validateEmail( theForm.elements['" + getFieldName() + "'].value ) ) {\n");
            emitJavaScriptFailCode(out);
            out.write("\t\t}\n");
            if (codeEmitted) {
                out.write("\t}\n");
            }
        }
        return true;
    }

    public boolean validate(String value) {
        if (!super.validate(value)) {
            return false;
        }
        if (value == null) {
            return true;
        }
        if (value.indexOf('@') == -1) {
            return false;
        }
        if (value.indexOf('.') == -1) {
            return false;
        }
        return value.indexOf(' ') == -1;
    }
}