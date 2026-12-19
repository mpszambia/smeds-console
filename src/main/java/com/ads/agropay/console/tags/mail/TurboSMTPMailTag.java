package com.ads.agropay.console.tags.mail;

import com.google.gson.Gson;
import org.apache.taglibs.standard.lang.support.ExpressionEvaluatorManager;

import jakarta.servlet.jsp.JspException;
import jakarta.servlet.jsp.PageContext;
import jakarta.servlet.jsp.tagext.BodyTagSupport;
import java.io.IOException;

public class TurboSMTPMailTag extends BodyTagSupport {
    private String hostEL;
    private String portEL;
    private String userEL;
    private String passwordEL;

    private String toNameEL;
    private String toEmailEL;

    private String ccNameEL;
    private String ccEmailEL;

    private String fromNameEL;
    private String fromEmailEL;

    private String subjectEL;
    private String bodyEL;
    private boolean html;

    public TurboSMTPMailTag() {
        html = false;
    }

    public void setHost(final String host) {
        hostEL = host;
    }

    public void setPort(final String port) {
        portEL = port;
    }

    public void setUser(final String user) {
        userEL = user;
    }

    public void setPassword(final String password) {
        passwordEL = password;
    }


    public void setToName(final String toName) {
        this.toNameEL = toName;
    }

    public void setToEmail(final String toEmail) {
        this.toEmailEL = toEmail;
    }

    public void setCcName(final String ccName) {
        this.ccNameEL = ccName;
    }

    public void setCcEmail(final String ccEmail) {
        this.ccEmailEL = ccEmail;
    }

    public void setFromName(final String fromName) {
        this.fromNameEL = fromName;
    }

    public void setFromEmail(final String fromEmail) {
        this.fromEmailEL = fromEmail;
    }

    public void setSubject(final String subject) {
        this.subjectEL = subject;
    }

    public void setBody(final String body) {
        this.bodyEL = body;
    }

    public void setHtml(boolean flag) {
        html = flag;
    }

    public int doAfterBody() throws JspException {
        String strHost = (String) ExpressionEvaluatorManager.evaluate("Host", hostEL, String.class, this, pageContext);
        String strPort = "25";
        if (portEL != null && portEL.length() != 0)
            strPort = (String) ExpressionEvaluatorManager.evaluate("Port", portEL, String.class, this, pageContext);
        String strUser = null;
        if (userEL != null && userEL.length() != 0)
            strUser = (String) ExpressionEvaluatorManager.evaluate("User", userEL, String.class, this, pageContext);
        String strPassword = null;
        if (passwordEL != null && passwordEL.length() != 0)
            strPassword = (String) ExpressionEvaluatorManager.evaluate("Password", passwordEL, String.class, this, pageContext);
        String toName = (String) ExpressionEvaluatorManager.evaluate("toName", toNameEL, String.class, this, pageContext);
        String toEmail = (String) ExpressionEvaluatorManager.evaluate("toEmail", toEmailEL, String.class, this, pageContext);
        String ccName = null;
        if (ccNameEL != null && ccNameEL.length() != 0)
            ccName = (String) ExpressionEvaluatorManager.evaluate("ccName", ccNameEL, String.class, this, pageContext);

        String ccEmail = null;
        if (ccEmailEL != null && ccEmailEL.length() != 0)
            ccEmail = (String) ExpressionEvaluatorManager.evaluate("ccEmail", ccEmailEL, String.class, this, pageContext);

        String fromName = null;
        if (fromNameEL != null && fromNameEL.length() != 0)
            fromName = (String) ExpressionEvaluatorManager.evaluate("fromName", fromNameEL, String.class, this, pageContext);

        String fromEmail = "";
        if (fromEmailEL != null && fromEmailEL.length() != 0)
            fromEmail = (String) ExpressionEvaluatorManager.evaluate("fromEmail", fromEmailEL, String.class, this, pageContext);


        String subject = "";
        if (subjectEL != null && subjectEL.length() != 0)
            subject = (String) ExpressionEvaluatorManager.evaluate("Subject", subjectEL, String.class, this, pageContext);

        String body = "";
        if (bodyEL != null && bodyEL.length() != 0){
            body = (String) ExpressionEvaluatorManager.evaluate("body", bodyEL, String.class, this, pageContext);
        }
        if (bodyContent != null){
            body = body + bodyContent.getString();
        }

        String SERVER_URL       = "https://api.turbo-smtp.com/api/mail/send";

        Mail mail = new Mail();
        mail.setFrom(fromEmail);
        mail.setTo(toEmail);
        mail.setSubject(subject);
        mail.setHtml_content(body);

        Gson jsonConverter = new Gson();
        String jsonMailString = jsonConverter.toJson(mail);

        TurboApiClient client = new TurboApiClient();

        String sendingMailResponse;
        try {
            sendingMailResponse = client.sendMail(strUser, strPassword, SERVER_URL, jsonMailString);
            System.out.println("TurboAPI server response: \n\n" + sendingMailResponse);
        } catch (IOException e) {
            // TODO Auto-generated catch block
            e.printStackTrace();
        } catch (Exception e) {
            // TODO Auto-generated catch block
            e.printStackTrace();
        }

        return 0;
    }

    public void release() {
        hostEL = null;
        portEL = null;
        userEL = null;
        passwordEL = null;
        toNameEL = null;
        toEmailEL = null;
        ccNameEL = null;
        ccEmailEL = null;
        fromNameEL = null;
        fromEmailEL = null;
        subjectEL = null;
        bodyEL = null;
        html = false;
    }

    public void setPageContext(PageContext pagecontext) {
        pageContext = pagecontext;
    }
}