<%@ page import="com.ads.agropay.persistence.security.views.Role" %>
<%@ page import="com.ads.agropay.persistence.security.views.User" %>
<%@ taglib prefix="util" uri="mps-util" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%--
  Created by IntelliJ IDEA.
  User: david.mulenga
  Date: Mar 1, 2011
  Time: 12:02:01 PM
  To change this template use File | Settings | File Templates.
--%>
<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<util:noCache/>


<%
    User currentUser = (User) session.getAttribute(User.SessionAttributeName);
    boolean hasCashBox = false;
    boolean managesVault = false;

    Role currentRole = currentUser.getRole();
    if (currentRole != null && currentRole.getRoleId() > 0) {
        // "Transaction account" (now: transaction account) is no longer a role setting; hasCashBox is unused
        managesVault = currentRole.isManagesVault();
    }

    pageContext.setAttribute("hasCashBox", hasCashBox);
    pageContext.setAttribute("managesVault", managesVault);
    pageContext.setAttribute("currentUser", currentUser);
%>

<html>
<head><title>Function Display</title></head>
<link rel="stylesheet" type="text/css" href="<c:url value="/dhtmlx/dataView/codebase/dhtmlxdataview.css"/>">
<script type="text/javascript" src="<c:url value="/dhtmlx/dataView/codebase/dhtmlxdataview.js"/>"></script>

<script type="text/javascript">
    var functionArray;
    var dhxView;
    var imagePath = '<c:url value="/images/modIcons/"/>';

    function setupDataView() {
        functionArray = new Array();
        dhxView = new dhtmlXDataView({
            container: "data_container",
            type: {

                template: "<div id='#ModuleName#' class='#css#' style='vertical-align:middle;'><table valign='middle' style='font-family:Tahoma;font-size:8pt;font-weight:bold;width:100%'><tr><td align='center'> &nbsp; #FunctionName#</td></tr><tr><td align='center'><img src='#Image#'></td></tr></table></div>",
                margin: 0,
                padding: 0,
                height: 70,
                width: 120
            },
            tooltip: {
                template: "#Description#"
            },
            drag: false
        });

        dhxView.attachEvent("onItemClick", onItemClick);

        if (${managesVault}) {
            addAdminFunction('Transfer Out', 'Transfer funds out', '<c:url value="../cash-management/transferOut.jsp"/>?module=${param.module}&locationId=${param.locationId}', 'safe_out2.png');
            addAdminFunction('Transactions', 'View transactions', '<c:url value="../cash-management/transactions.jsp"/>?module=${param.module}&locationId=${param.locationId}', 'safe.png');
            addAdminFunction('Transfer In', 'Transfer funds in', '<c:url value="../cash-management/transferIn.jsp"/>?module=${param.module}&locationId=${param.locationId}', 'safe_into2.png');
        }
        else if (${!managesVault}) {
            addAdminFunction('Transfer In', 'Transfer funds in', '<c:url value="../cash-management/transferIn.jsp"/>?', 'safe_into2.png');
            addAdminFunction('Transfer Out', 'Transfer funds out', '<c:url value="../cash-management/transferOut.jsp"/>?${param.module}&locationId=${param.locationId}', 'safe_out2.png');
        }

    }

    function addAdminFunction(functionName, description, targetUrl, img) {
        functionArray[functionName] = targetUrl;
        dhxView.add({
            FunctionName: functionName,
            Image: imagePath + img,
            Description: description
        });


    }

    function onItemClick(itemId, ev, html) {

        var functionName = dhxView.get(itemId).FunctionName;
        var functionUrl = functionArray[functionName];

        parent.displayFunction(functionUrl);
    }

</script>

<body style="width:100%;height:100%;overflow:hidden;margin:0;padding:0">
<div id="data_container" style="width:100%;height:100%;margin:0;padding:0"></div>

<script type="text/javascript">
    setupDataView();
</script>
</body>
</html>