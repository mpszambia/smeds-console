<%@ page import="com.ads.agropay.console.services.ConsoleApplicationCore" %>
<%@ page import="com.ads.agropay.persistence.rest.resources.SchemeResource" %>
<%@ page import="com.ads.agropay.persistence.security.views.User" %>
<%@ page import="com.ads.agropay.persistence.views.RestResponse" %>
<%@ page import="com.ads.agropay.persistence.views.SchemeConfigurationXRef" %>
<%@ page contentType="text/html" %>

<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="sql" uri="http://java.sun.com/jsp/jstl/sql" %>
<%@ taglib prefix="util" uri="mps-util" %>
<util:noCache/>
<%

    String output = "-4|Unknown error.";
    User user = (User) session.getAttribute(User.SessionAttributeName);

    try {

        Long schemeId = Long.valueOf(request.getParameter("schemeId"));
        Long configId = Long.valueOf(request.getParameter("configId"));
        Boolean state = Boolean.valueOf(request.getParameter("state"));
        boolean success = false;
        String message = null;
        String payLoad = null;
        SchemeResource schemeResource = ConsoleApplicationCore.getInstance().getSchemeResource();
        if (state) {
            SchemeConfigurationXRef schemeConfigurationXRef = new SchemeConfigurationXRef();
            schemeConfigurationXRef.setSchemeId(schemeId);
            schemeConfigurationXRef.setConfigId(configId);
            schemeConfigurationXRef.setCreatedBy(user.getUserId());
            RestResponse<Long> restResponse = schemeResource.setSchemeConfiguration(schemeConfigurationXRef);
            success = restResponse.isSuccess();
            message = restResponse.getMessage();
            payLoad = restResponse.getPayload().toString();

        } else {
            RestResponse<Boolean> restResponse = schemeResource.clearSchemeConfiguration(schemeId, configId);
            success = restResponse.isSuccess();
            message = restResponse.getMessage();
            payLoad = restResponse.getPayload().toString();
        }

        if (success) {
            output = "0|" + payLoad;
        } else {
            output = "-1|" + message;
        }

    } catch (Throwable ex) {
        ex.printStackTrace();
        output = "-4|Action failed. " + ex.getMessage();
    }
    System.out.println("output ==> " + output);
    out.print(output);

%>

