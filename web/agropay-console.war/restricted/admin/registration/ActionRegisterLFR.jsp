<%@ page import="com.ads.agropay.console.services.ConsoleApplicationCore" %>
<%@ page contentType="text/html" %>

<%@ page contentType="text/html" %>
<%

    String html = "";
    try {

        String plantName = request.getParameter("plantName");
        String vehicleRegistration = request.getParameter("vehicleRegistration");
        String vehicleType = request.getParameter("vehicleType");
        String vehicleIsRegistered = request.getParameter("vehicleIsRegistered");
        String ownerName = request.getParameter("ownerName");
        String createdBy = request.getParameter("createdBy");
        ConsoleApplicationCore.getInstance().getBusinessOperationsResource().createLFR(plantName,
                vehicleRegistration,
                vehicleType,
                vehicleIsRegistered,
                ownerName,
                createdBy);

    } catch (Exception ex) {
        ex.printStackTrace();
    } finally {
        out.write(html);
    }

%>
