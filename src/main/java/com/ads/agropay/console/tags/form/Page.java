package com.ads.agropay.console.tags.form;

import java.io.IOException;
import java.io.Writer;
import java.util.HashSet;
import java.util.Set;

// Referenced classes of package net.fiol.taglib.forms:
//            Form

public class Page {

    public Page() {
        emittedValidators = new HashSet();
    }

    public void emitJavaScript(Form form, Writer out)
            throws IOException {
        form.emitJavaScript(out, emittedValidators);
    }

    protected Set emittedValidators;
}