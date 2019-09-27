<%@ page import="com.ads.agropay.console.services.ConsoleApplicationCore" %>
<%@ page import="com.ads.agropay.persistence.security.views.Location" %>
<%@ page import="com.ads.agropay.persistence.views.District" %>
<%@ page import="com.ads.agropay.persistence.views.Province" %>
<%@ page import="com.ads.agropay.persistence.views.enums.LocationType" %>
<%@ page import="java.util.ArrayList" %>
<%@ page import="java.util.List" %>
<%--
 Created by IntelliJ IDEA.
 User: marcus.achiume
 Date: Oct 2, 2012
 Time: 2:19:41 PM
 To change this template use File | Settings | File Templates.
--%>
<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="util" uri="mps-util" %>

<util:noCache/>
<%
    String output = "-4|Unknown error.";
    String value = null;
    try {

        String type = request.getParameter("type");
        String id = request.getParameter("id");
        if (type.equalsIgnoreCase("provinces")) {
            //work on provinces only
            if (id.equalsIgnoreCase("all")) {
                //get all the provinces
                List<Province> provinces = ConsoleApplicationCore.getInstance().getProvinceResource().getAllProvinces().getPayload().getValues();
                output = "0|";
                for (Province province : provinces) {
                    value = province.getProvinceName() + "@" + province.getProvinceId() + ",";
                    output = output + value;
                }
            } else {
                //return a specific district
            }
        } else if (type.equalsIgnoreCase("districts")) {
            //work on districts only
            List<District> districts = new ArrayList<District>();
            output = "0|";
            if (id.equalsIgnoreCase("all")) {
                //get all the provinces
                districts = ConsoleApplicationCore.getInstance().getDistrictResource().getAllDistricts().getPayload().getValues();
            } else {
                //return districts for a specific province
                districts = ConsoleApplicationCore.getInstance().getDistrictResource().getDistrictsByProvinceId(Long.parseLong(id)).getPayload().getValues();
            }
            for (District district : districts) {
                value = district.getDistrictName() + "@" + district.getDistrictId() + ",";
                output = output + value;
            }
        } else if (type.equalsIgnoreCase("satellites")) {
            //work on satellites only
            List<Location> satellites = new ArrayList<Location>();
            output = "0|";
            if (id.equalsIgnoreCase("all")) {
                //get all the satellites
                satellites = ConsoleApplicationCore.getInstance().getLocationResource().getLocationsByType(LocationType.SATELLITE_DEPOT.toString()).getPayload().getValues();
            } else {
                //return satellites for a specific district
                satellites = ConsoleApplicationCore.getInstance().getDistrictResource().getDistrictSatellites(Long.parseLong(id)).getPayload().getValues();
            }
            for (Location satellite : satellites) {
                value = satellite.getLocationName() + "@" + satellite.getLocationId() + ",";
                output = output + value;
            }
        }

    } catch (Exception ex) {
        output = "-4|Internal server error. " + ex.getMessage() + ".";
        ex.printStackTrace();
    }

    out.print(output);

%>