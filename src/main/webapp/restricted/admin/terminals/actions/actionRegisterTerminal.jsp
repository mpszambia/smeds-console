<%@ page import="com.ads.agropay.console.services.ConsoleApplicationCore" %>
<%@ page import="com.ads.agropay.persistence.rest.resources.TerminalResource" %>
<%@ page import="com.ads.agropay.persistence.security.views.User" %>
<%@ page import="com.ads.agropay.persistence.views.Terminal" %>
<%@ page contentType="text/html" %>

<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="sql" uri="http://java.sun.com/jsp/jstl/sql" %>
<%@ taglib prefix="util" uri="mps-util" %>
<util:noCache/>
<%

    String output = "-4|Unknown error.";
    User user = (User) session.getAttribute(User.SessionAttributeName);
    Terminal terminal = new Terminal();
    try {

        String imei = request.getParameter("imei");
        Long districtId = Long.valueOf(request.getParameter("districtId"));
        Boolean state = Boolean.valueOf(request.getParameter("state"));
        boolean success = false;
        String message = null;
        String payLoad = null;
        TerminalResource terminalResource = ConsoleApplicationCore.getInstance().getTerminalResource();
        terminalResource.registerTerminal(terminal);
        if(success) {
            output = "0|"+payLoad;
        } else{
            output = "-1|"+message;
        }

    } catch (Throwable ex) {
        ex.printStackTrace();
        output = "-4|Action failed. "+ex.getMessage();
    }
    System.out.println("output ==> " + output);
    out.print(output);

%>

