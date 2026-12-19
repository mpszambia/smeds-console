<%--
  Created by IntelliJ IDEA.
  User: marcus.achiume
  Date: Jul 20, 2010
  Time: 1:01:41 PM
  To change this template use File | Settings | File Templates.
--%>
<%@ page import="com.ads.agropay.console.services.DatabaseConnector" %>
<%@ page import="com.ads.agropay.persistence.views.Scheme" %>
<%@ page import="com.ads.agropay.persistence.views.enums.LocationType" %>
<%@ page import="java.sql.Connection" %>
<%@ page import="java.sql.ResultSet" %>
<%@ page import="java.sql.SQLException" %>
<%@ page import="java.sql.Statement" %>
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

    Scheme scheme = (Scheme) session.getAttribute(Scheme.class.getName());
    pageContext.setAttribute("scheme", scheme);
    System.out.println("getthis :"+scheme.getSchemeId());

    response.addHeader("Expires", "-1");
    response.addHeader("Pragma", "no-cache");
    response.setContentType("text/xml");
    Connection connection = null;
    Statement statement = null;
    ResultSet resultSet = null;
    String posStart = request.getParameter("posStart");

    if (posStart == null) {
        posStart = "0";
    }
    String count = request.getParameter("count");
    if (count == null) {
        count = "100";
    }
    connection = DatabaseConnector.getConnection();
    try {
        String locationQuery = "SELECT l.locationId, l.locationName, o.organizationName, l.locationType, t.townName,l.active " +
                " FROM scheme_locations sl, locations l, towns t, organizations o " +
                " WHERE sl.schemeId =  " + scheme.getSchemeId() +
                " AND sl.locationId = l.locationId " +
                " AND l.townId = t.townId " +
                " AND o.organizationId = l.parentOrganizationId ";
        String userConstraint = "";
        locationQuery += userConstraint;

        //the count query should match the where clause above for discrimination only
        String sqlCount = "SELECT COUNT(*) as cnt " +
                " FROM (" + locationQuery + ") as tbl ";
        sqlCount += userConstraint;

        String totalCount = "";
        if (posStart.equals("0")) {
            statement = connection.createStatement();
            resultSet = statement.executeQuery(sqlCount);
            resultSet.next();
            totalCount = resultSet.getString("cnt");
            resultSet.close();
        }
        //add order by
        locationQuery += " ORDER BY locationName ASC  ";
        //and limit statements
        locationQuery += " LIMIT " + posStart + "," + count;

        long locationId = 0;
        String contextPath = application.getContextPath();
        Boolean active = true;
        int numbers = 0;
        String img, locationName, districtName, organization, type, isActive = null;
        statement = connection.createStatement();
        resultSet = statement.executeQuery(locationQuery);
        out.println("<rows total_count='" + totalCount + "' pos='" + posStart + "'>");
        while (resultSet.next()) {
            locationId = resultSet.getLong("locationId");
            locationName = resultSet.getString("locationName");
            organization = resultSet.getString("organizationName");
            districtName = resultSet.getString("townName");
            type = LocationType.resolve(resultSet.getString("locationType")).getName();
            active = resultSet.getBoolean("active");
            if (active) {
                img = contextPath + "/dhtmlx/datagrid/codebase/imgs/green.gif";
                isActive = "Yes";
            } else {
                img = contextPath + "/dhtmlx/datagrid/codebase/imgs/red.gif";
                isActive = "No";
            }
            out.println("<row id='" + locationId + "'>");
            out.println("<cell>");
            out.println(numbers);
            out.println("</cell>");
            out.println("<cell>");
            out.println(img);
            out.println("</cell>");
            out.println("<cell>");
            out.println(organization);
            out.println("</cell>");
            out.println("<cell>");
            out.println(locationName);
            out.println("</cell>");
            out.println("<cell>");
            out.println(districtName);
            out.println("</cell>");
            out.println("<cell>");
            out.println(type);
            out.println("</cell>");
            out.println("</row>");
            numbers++;
        }
        out.write("</rows>");
    } catch (Throwable ex) {
        ex.printStackTrace();
    } finally {

        try {
            if (resultSet != null) {
                resultSet.close();
            }

            if (statement != null) {
                statement.close();
            }

            if (connection != null) {
                connection.close();
            }

        } catch (SQLException sqe) {
            sqe.printStackTrace();
        }

    }


%>
