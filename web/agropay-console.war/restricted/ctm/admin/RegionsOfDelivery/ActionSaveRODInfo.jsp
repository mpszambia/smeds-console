<%@ page import="com.ads.agropay.console.services.ConsoleApplicationCore" %>
<%@ page import="com.ads.agropay.persistence.views.RegionOfDelivery" %>

<%@ page contentType="text/html" %>

<%@ page contentType="text/html" %>
<%
    try {


        String regionName = request.getParameter("regionName");
        String priority = request.getParameter("priority");
        String id = request.getParameter("id");

        RegionOfDelivery regionOfDelivery = ConsoleApplicationCore.getInstance().getRegionOfDeliveryResource().getRODById(id).getPayload();
        regionName = regionName.trim();
        regionOfDelivery.setRegionName(regionName);
        regionOfDelivery.setPriority(Integer.parseInt(priority));
        ConsoleApplicationCore.getInstance().getRegionOfDeliveryResource().update(regionOfDelivery);


    } catch (Exception ex) {
        ex.printStackTrace();
    }

%>
