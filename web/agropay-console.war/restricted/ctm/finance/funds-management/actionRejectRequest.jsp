<%@ page import="com.mps.transfers.domain.business.interfaces.CashManagementRequestControllerInterface" %>
<%@ page import="com.mps.transfers.domain.model.responses.CashManagementRequestResponse" %>
<%@ page import="com.mps.transfers.security.web.views.User" %>
<%@ page import="com.mps.transfers.spring.SpringApplicationContext" %>
<%@ taglib prefix="util" uri="mps-util" %>

<util:noCache/>

<%

    try {
        Long requestId = new Long(request.getParameter("requestId"));

        User currentUser = (User) session.getAttribute(User.SessionAttributeName);

        CashManagementRequestControllerInterface requestController = (CashManagementRequestControllerInterface) SpringApplicationContext.getApplicationContext().getBean("cashManagementRequestController");

        CashManagementRequestResponse requestResponse = requestController.rejectRequest(requestId, currentUser.getUserId());

        if (requestResponse.isRequestSuccessful()) {
            out.print("<font color=\"green\">" + requestResponse.getMessage() + "</font>");
        } else {
            out.print("<font color=\"red\">" + requestResponse.getMessage() + "</font>");
        }

    } catch (Exception ex) {
        ex.printStackTrace();
    }

%>