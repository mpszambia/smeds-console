<%--
  Created by IntelliJ IDEA.
  User: marcus.achiume
  Date: Jul 20, 2010
  Time: 1:01:41 PM
  To change this template use File | Settings | File Templates.
--%>
<%@ page import="com.ads.agropay.console.services.ConsoleApplicationCore" %>
<%@ page import="com.ads.agropay.persistence.rest.resources.LocationResource" %>
<%@ page import="com.ads.agropay.persistence.security.views.Location" %>
<%@ page import="com.ads.agropay.persistence.security.views.User" %>
<%@ page import="java.util.ArrayList" %>
<%@ page import="java.util.List" %>
<%@ taglib prefix="util" uri="mps-util" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="sql" uri="http://java.sun.com/jsp/jstl/sql" %>
<%@ taglib prefix="mps-util" uri="mps-util" %>
<mps-util:noCache/>
<%

    // set content type and xml tag
    response.addHeader("Expires", "-1");
    response.addHeader("Pragma", "no-cache");
    response.setContentType("text/xml");

    // define variables from incoming columnValuesArray
    String posStart = "";
    if (request.getParameter("posStart") != null) {
        posStart = request.getParameter("posStart");
    } else {
        posStart = "0";
    }

    String count = "";
    if (request.getParameter("count") != null) {
        count = request.getParameter("count");
    } else {
        count = "500";
    }

    User currentUser = (User) session.getAttribute(User.SessionAttributeName);
    pageContext.setAttribute("currentUser", currentUser);

    String constraints = "";
    String orderBy = "";
    boolean isSet = false;

    Boolean searching = Boolean.parseBoolean(request.getParameter("searching"));
    String locationType = request.getParameter("locationType");
    LocationResource locationResource = ConsoleApplicationCore.getInstance().getLocationResource();
    List<Location> locations = new ArrayList<Location>();
    try {
        if (searching) {
            String searchValue = request.getParameter("searchValue");
            if(searchValue!=null && searchValue.length()>0){
                locations = locationResource.getLocationsWithNameLike(searchValue).getPayload().getValues();
            }else if (locationType.equalsIgnoreCase("0")) {
                locations = locationResource.getAllLocations().getPayload().getValues();
            } else {
                locations = locationResource.getLocationsByType(locationType).getPayload().getValues();
            }
        } else {
            locations = locationResource.getAllLocations().getPayload().getValues();
        }

        String town = "";
        long locationId;
        String locationName;
        String img = null;
        String isActive;
        String type = null;
        int numbers = 1;
        String contextPath = application.getContextPath();

        out.write("<rows>");
        for (Location loc : locations) {
            locationId = loc.getLocationId();
            locationName = loc.getLocationName();
            type = com.ads.agropay.persistence.views.enums.LocationType.resolve(loc.getLocationType()).getName();
            if (loc.isActive()) {
                img = contextPath + "/dhtmlx/datagrid/codebase/imgs/green.gif";
            } else {
                img = contextPath + "/dhtmlx/datagrid/codebase/imgs/red.gif";
            }


            isActive = loc.isActive() ? "Active" : "Inactive";
            out.println("<row id='" + locationId + "'>");
            out.println("<cell>");
            out.println(numbers);
            out.println("</cell>");
            out.println("<cell>");
            out.println(img);
            out.println("</cell>");
            out.println("<cell>");
            out.println(locationName);
            out.println("</cell>");
            out.println("<cell>");
            out.println(loc.getTownName());
            out.println("</cell>");
            out.println("<cell>");
            out.println(loc.getParentOrganizationName());
            out.println("</cell>");
            out.println("<cell>");
            out.println(type);
            out.println("</cell>");
            out.println("<cell>");
            out.println(isActive);
            out.println("</cell>");
            out.println("</row>");
            numbers++;
        }

        out.write("</rows>");
    } catch (Exception ex) {
        ex.printStackTrace();
    }


%>
