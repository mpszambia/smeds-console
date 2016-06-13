<%@ page import="com.mps.transfers.domain.business.interfaces.FundsControllerInterface" %>
<%@ page import="com.mps.transfers.spring.SpringApplicationContext" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="util" uri="mps-util" %>

<util:noCache/>
<%
    try {
        String locationId = request.getParameter("locationId");
        if (locationId != null) {
            FundsControllerInterface fundsController = (FundsControllerInterface) SpringApplicationContext.getApplicationContext().getBean("fundsController");

            fundsController.reopenLocation(Long.valueOf(locationId));
        }
    } catch (Exception ex) {
        ex.printStackTrace();
    }

%>


<c:redirect url="NoContext.jsp"/>