<%@ page import="com.ads.agropay.console.services.ConsoleApplicationCore" %>
<%@ page import="com.ads.agropay.persistence.views.Driver" %>
<%--
  Created by IntelliJ IDEA.
  User: marcus.achiume
  Date: Aug 16, 2010
  Time: 10:52:25 AM
  To change this template use File | Settings | File Templates.
--%>
<%--<%@ page contentType="application/xml" %>--%>
<%
    String driverRegistration = request.getParameter("registration");
    Driver driver = new Driver();
    try {
        if (driverRegistration != null) {
            driverRegistration = driverRegistration.trim();
            driver = ConsoleApplicationCore.getInstance().getRegisteredDriver(driverRegistration, false);
            if (driver == null || !driver.objectValid()) {
                driver = new Driver();
            }
        } else {
            driver = new Driver();
        }
    } catch (Throwable exception) {
        System.out.println("exception = " + exception.getMessage());
        driver = new Driver();
    } finally {
        if (driver != null) {
            String data = driver.toString();
            System.out.println("data = " + data);
            out.write(data);
        }

    }

%>