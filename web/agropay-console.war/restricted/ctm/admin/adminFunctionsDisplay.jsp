<%@ page import="com.ads.agropay.persistence.security.views.User" %>
<%--
  Created by IntelliJ IDEA.
  User: marcus.achiume
  Date: Aug 23, 2010
  Time: 12:21:05 PM
  To change this template use File | Settings | File Templates.
--%>
<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<html>
<head><title>Simple jsp page</title></head>

<link rel="stylesheet" type="text/css" href="<c:url value="/dhtmlx/dataView/codebase/dhtmlxdataview.css"/>">
<script src="<c:url value="/dhtmlx/dataView/codebase/dhtmlxdataview.js"/>"></script>

<%
    String width = request.getParameter("gridWidth");
    User currentUser = (User) session.getAttribute(User.SessionAttributeName);
    pageContext.setAttribute("currentUser", currentUser);
    pageContext.setAttribute("width", width);
%>

<script>

    var functionArray;
    var view;

    function setupDataView() {
        functionArray = new Array();
        view = new dhtmlXDataView({
            container: "data_container",
            type: {
                template: "<div id='#ModuleName#' class='#css#' style='vertical-align:middle;' ><table valign='middle' style='font-family:Tahoma;font-size:8pt;font-weight:bold;width:100%'><tr><td> &nbsp; #FunctionName#</td></tr></table></div>",
                margin: 0,
                padding: 0,
                height: 25,
                width: ${width}
            },
            tooltip: {
                template: "#Description#"
            },

            drag: false
        });

        view.attachEvent("onItemClick", onItemClick);

        addAdminFunction('Manage Organizations', 'Manage Organizations', '<c:url value="/restricted/ctm/admin/Organizations/Organizations.jsp"/>');
        addAdminFunction('Manage Locations', 'Manage FRA Locations', '<c:url value="/restricted/ctm/admin/Locations/Locations.jsp"/>');
        addAdminFunction('Manage Banks', 'Manage FRA Banks', '<c:url value="/restricted/ctm/admin/Banks/Banks.jsp"/>');
        <%--addAdminFunction('Manage Orders', 'Manage Order', '<c:url value="/restricted/ctm/admin/Orders/Orders.jsp"/>');--%>
        <%--addAdminFunction('Manage Customers', 'Manage Farmers', '<c:url value="/restricted/ctm/admin/Customers/Customers.jsp"/>');--%>
        <%--addAdminFunction('Manage Regions of Delivery', 'Manage Regions of Delivery', '<c:url value="/restricted/ctm/admin/RegionsOfDelivery/RegionsOfDelivery.jsp"/>');--%>
        <%--addAdminFunction('View Prioritizations', 'View LFR prioritization results', '<c:url value="/restricted/admin/Prioritizations/Prioritizations.jsp"/>');--%>
        <%--addAdminFunction('Manage Users', 'Manage System Users', '<c:url value="/restricted/ctm/admin/Users/Users.jsp"/>');--%>

        <%--addAdminFunction('Manage Reports', 'A listing of reports', '<c:url value="/restricted/admin/Reports/Reports.jsp"/>');--%>
        <%--addAdminFunction('Fee Schedule', 'Fee schedule', '<c:url value="/restricted/admin/Fees/Fees.jsp"/>');--%>
    }

    function addAdminFunction(functionName, description, targetUrl) {
        functionArray[functionName] = targetUrl;
        view.add({
            FunctionName: functionName,
            Description: description
        });


    }

    function onItemClick(itemId, ev, html) {

        var functionName = view.get(itemId).FunctionName;
        var functionUrl = functionArray[functionName];

        parent.displayFunction(functionUrl);
    }

</script>

<body style="width:100%;height:100%;overflow:hidden;margin:0;padding:0">
<div id="data_container" style="width:100%;height:100%;margin:0;padding:0"></div>

<script>
    setupDataView();
</script>

</body>

</html>