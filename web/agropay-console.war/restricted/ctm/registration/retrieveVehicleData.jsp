<%@ page import="com.ads.agropay.console.services.ConsoleApplicationCore" %>
<%@ page import="com.ads.agropay.persistence.views.Vehicle" %>
<%--
  Created by IntelliJ IDEA.
  User: marcus.achiume
  Date: Aug 16, 2010
  Time: 10:52:25 AM
  To change this template use File | Settings | File Templates.
--%>
<%--<%@ page contentType="application/xml" %>--%>
<%
    String vehicleRegistration = request.getParameter("registration");
    Vehicle vehicle = new Vehicle();
    try {
        if (vehicleRegistration != null) {
            vehicleRegistration = vehicleRegistration.trim();
            vehicle = ConsoleApplicationCore.getInstance().getRegisteredVehicle(vehicleRegistration,false);
            if (vehicle == null || !vehicle.objectValid()()()) {
                vehicle = new Vehicle();
            }
        } else {
            vehicle = new Vehicle();
        }
    } catch (Throwable exception) {
        System.out.println("exception = " + exception.getMessage());
        vehicle = new Vehicle();
    } finally {
        if (vehicle != null) {
            String data = vehicle.toString();
            System.out.println("data = " + data);
            out.write(data);
        }

    }

%>