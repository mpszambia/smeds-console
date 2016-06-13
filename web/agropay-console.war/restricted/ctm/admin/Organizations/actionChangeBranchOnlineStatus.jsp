<%@ page import="com.ads.agropay.persistence.security.views.User" %>
<%@ page import="com.mps.transfers.domain.business.interfaces.SecurityControllerInterface" %>
<%@ page import="com.mps.transfers.security.web.business.SessionManager" %>
<%@ page import="com.mps.transfers.spring.SpringApplicationContext" %>
<%@ taglib prefix="util" uri="mps-util" %>
<%--
  Created by IntelliJ IDEA.
  User: marcus.achiume
  Date: Feb 29, 2012
  Time: 10:35:27 AM
  To change this template use File | Settings | File Templates.
--%>

<util:noCache/>

<%
    String output = "";
    boolean isBranchOnline;
    try {
        User user = SessionManager.getCurrentSessionUser(request);

        SecurityControllerInterface securityController = (SecurityControllerInterface) SpringApplicationContext.getApplicationContext().getBean("securityController");

        long locationId = new Long(request.getParameter("locationId"));
        isBranchOnline = new Boolean(request.getParameter("isBranchOnline"));
        /*String offlineComments = request.getParameter("offlineComments");

        offlineComments = (offlineComments != null ? offlineComments : "");*/

        String offlineComments = "Branch is offline.";

        com.mps.transfers.domain.model.responses.Response serverResponse = securityController.setBranchOnline(locationId, isBranchOnline, user.getUserId(), offlineComments);

        if (serverResponse.isRequestSuccessful()) {
            output = serverResponse.isRequestSuccessful() + "*<font color=\"green\">" + serverResponse.getMessage() + "</font>";
        } else {
            output = serverResponse.isRequestSuccessful() + "*<font color=\"red\">" + serverResponse.getMessage() + "</font>";
        }

    } catch (Exception ex) {
        output = "false*<font color=\"red\">Internal server error.</font>";
        ex.printStackTrace();
    }

    out.print(output);
%>