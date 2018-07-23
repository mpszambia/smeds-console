<%@ page import="com.ads.agropay.console.services.ConsoleApplicationCore" %>
<%@ page import="com.ads.agropay.persistence.views.Load" %>
<%@ page import="com.ads.agropay.persistence.views.RestResponse" %>

<%--
  Created by IntelliJ IDEA.
  User: marcus.achiume
  Date: Aug 16, 2010
  Time: 10:52:25 AM
  To change this template use File | Settings | File Templates.
--%>
<%--<%@ page contentType="application/xml" %>--%>
<%
    String orderNumber = request.getParameter("orderNumber");
    Load load = new Load();
    try {
        if (orderNumber != null) {
            orderNumber = orderNumber.trim();
            RestResponse<Load> restResponse = ConsoleApplicationCore.getInstance().getLoadResource().getOrderByOrderNumber(orderNumber);
            if (restResponse.isSuccess()) {
                load = restResponse.getPayload();
            }
            if (load == null || !load.objectValid()) {
                load = new Load();
            }
        } else {
            load = new Load();
        }
    } catch (Throwable exception) {
        System.out.println("exception = " + exception.getMessage());
        load = new Load();
    } finally {
        if (load != null) {
            String data = load.toString();
            System.out.println("data = " + data);
            out.write(data);
        }

    }

%>