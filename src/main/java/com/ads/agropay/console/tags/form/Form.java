package com.ads.agropay.console.tags.form;

import jakarta.servlet.http.HttpServletRequest;
import java.io.IOException;
import java.io.Writer;
import java.util.*;

public class Form {
    protected String name;
    protected List validators;

    public Form() {
        name = "vsForm";
        validators = new ArrayList();
    }

    public void setName(String name) {
        this.name = name;
    }

    public void reset() {
        validators.clear();
    }

    public String getName() {
        return name;
    }

    public void addValidator(Validator validator) {
        validators.add(validator);
    }

    public Iterator getValidators() {
        return validators.iterator();
    }

    public void emitJavaScript(Writer out)
            throws IOException {
        emitJavaScript(out, ((Set) (new HashSet())));
    }

    public void emitJavaScript(Writer out, Set emittedValidators)
            throws IOException {
        out.write("<script language=\"JavaScript\">\n");
        for (Iterator i = getValidators(); i.hasNext(); ) {
            Validator validator = (Validator) i.next();
            String className = validator.getClass().getName();
            if (!emittedValidators.contains(className)) {
                validator.emitJavaScript(out, true);
                emittedValidators.add(className);
            }
        }

        out.write("function validate" + getName() + "(theForm)\n");
        out.write("{\n");
        out.write("   var ok  = true;\n");
        out.write("   var msg = \"\";\n");
        Validator validator;
        for (Iterator i = getValidators(); i.hasNext(); validator.afterEmitJavaScript(out)) {
            validator = (Validator) i.next();
            validator.beforeEmitJavaScript(out);
            validator.emitJavaScript(out, false);
        }
        out.write("\n");
        out.write("   if (!ok)\n");
        out.write("   {\n");
        out.write("      alert(msg);\n");
        out.write("   }\n");
        out.write("   return ok;\n");
        out.write("}\n");
        out.write("</script>\n");
    }

    public List validate(HttpServletRequest request) {
        List errors = new ArrayList();
        String fromString[] = request.getParameterValues("_validate_");
        if (fromString != null) {
            for (int i = 0; i < fromString.length; i++) {
                Validator validator = Validator.fromString(fromString[i]);
                if (!validator.validate(request)) {
                    errors.add(validator.getMessage());
                }
            }
        }
        return errors;
    }


}