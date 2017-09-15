<%@ page import="com.ads.agropay.console.services.ConsoleApplicationCore" %>
<%@ page import="com.ads.agropay.persistence.rest.resources.TerminalResource" %>
<%@ page import="com.ads.agropay.persistence.security.views.User" %>
<%@ page import="com.ads.agropay.persistence.views.RestResponse" %>
<%@ page import="com.ads.agropay.persistence.views.TerminalConfigurationXRef" %>
<%@ page contentType="text/html" %>

<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="sql" uri="http://java.sun.com/jsp/jstl/sql" %>
<%@ taglib prefix="util" uri="mps-util" %>
<util:noCache/>
<%

    String output = "-4|Unknown error.";
    User user = (User) session.getAttribute(User.SessionAttributeName);

    try {

        Long terminalId = Long.valueOf(request.getParameter("terminalId"));
        Long settingId = Long.valueOf(request.getParameter("settingId"));
        Boolean state = Boolean.valueOf(request.getParameter("state"));
        boolean success = false;
        String message = null;
        String payLoad = null;
        TerminalResource terminalResource = ConsoleApplicationCore.getInstance().getTerminalResource();
        if(state) {
            TerminalConfigurationXRef terminalConfigurationXRef = new TerminalConfigurationXRef();
            terminalConfigurationXRef.setTerminalId(terminalId);
            terminalConfigurationXRef.setSettingId(settingId);
            terminalConfigurationXRef.setCreatedBy(user.getUserId());
            RestResponse<Long> restResponse = terminalResource.setTerminalConfiguration(terminalConfigurationXRef);
            success = restResponse.isSuccess();
            message = restResponse.getMessage();
            payLoad = restResponse.getPayload().toString();

        }else{
            RestResponse<Boolean> restResponse = terminalResource.clearTerminalConfiguration(terminalId,settingId);
            success = restResponse.isSuccess();
            message = restResponse.getMessage();
            payLoad = restResponse.getPayload().toString();
        }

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

