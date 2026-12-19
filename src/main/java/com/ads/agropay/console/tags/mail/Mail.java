package com.ads.agropay.console.tags.mail;

public class Mail {

    private String from;
    private String to;
    private String cc;
    private String bcc;
    private String subject;
    private String content;
    private String html_content;
    private String custom_headers;
    private String mime_raw;

    public Mail() {

    }

    public String getFrom() {
        return from;
    }

    public void setFrom(String from) {
        this.from = from;
    }

    public String getTo() {
        return to;
    }

    public void setTo(String to) {
        this.to = to;
    }

    public String getCc() {
        return cc;
    }

    public void setCc(String cc) {
        this.cc = cc;
    }

    public String getBcc() {
        return bcc;
    }

    public void setBcc(String bcc) {
        this.bcc = bcc;
    }

    public String getSubject() {
        return subject;
    }

    public void setSubject(String subject) {
        this.subject = subject;
    }

    public String getContent() {
        return content;
    }

    public void setContent(String content) {
        this.content = content;
    }

    public String getHtml_content() {
        return html_content;
    }

    public void setHtml_content(String html_content) {
        this.html_content = html_content;
    }

    public String getCustom_headers() {
        return custom_headers;
    }

    public void setCustom_headers(String custom_headers) {
        this.custom_headers = custom_headers;
    }

    public String getMime_raw() {
        return mime_raw;
    }

    public void setMime_raw(String mime_raw) {
        this.mime_raw = mime_raw;
    }
}
