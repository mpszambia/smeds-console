<%@ page import="com.ads.agropay.console.services.ConsoleApplicationCore" %>
<%@ page import="com.ads.agropay.persistence.security.views.User" %>
<%@ page import="com.ads.agropay.persistence.views.ProductOrder" %>
<%@ page import="com.ads.agropay.persistence.views.enums.DualControlStatus" %>
<%@ page import="org.joda.time.DateTime" %>
<%@ page import="java.sql.Timestamp" %>
<%@ page import="java.text.SimpleDateFormat" %>
<%@ page contentType="text/html" %>

<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="sql" uri="http://java.sun.com/jsp/jstl/sql" %>

<%
    SimpleDateFormat dateFormat = new SimpleDateFormat("dd/MM/yy HH:mm:ss");
    Long productOrderId = Long.parseLong(request.getParameter("productOrderId"));
    ProductOrder productOrder = ConsoleApplicationCore.getInstance().getProductOrderResource().getProductOrderById(productOrderId).getPayload();
    DateTime transferDate, authorizationDate;
    Timestamp creationTime = productOrder.getCreationTime();
    Timestamp authorizationTimestamp = productOrder.getApprovalDate();
    User currentUser = (User) session.getAttribute(User.SessionAttributeName);


    transferDate = new DateTime(creationTime);
    authorizationDate = new DateTime(authorizationTimestamp);

    pageContext.setAttribute("formattedRequestDate", dateFormat.format(transferDate.toDate()));
    pageContext.setAttribute("formattedAuthorizationDate", dateFormat.format(authorizationDate.toDate()));
    pageContext.setAttribute("productOrderId", productOrderId);
    pageContext.setAttribute("productOrder", productOrder);
    pageContext.setAttribute("reviewApproved", DualControlStatus.REVIEW_APPROVED);
    pageContext.setAttribute("reviewRejected", DualControlStatus.REVIEW_REJECTED);
    pageContext.setAttribute("approvalGranted", DualControlStatus.APPROVAL_GRANTED);
    pageContext.setAttribute("approvalDenied", DualControlStatus.APPROVAL_DENIED);
    pageContext.setAttribute("currentUser", currentUser);


%>

<head>
    <title>No Context</title>
    <link rel=stylesheet href="<c:url value="/css/applicationStyle.css"/>" type="text/css">
    <link rel="stylesheet" type="text/css" href="<c:url value="/dhtmlx/layout/codebase/dhtmlxlayout.css"/>">
    <link rel="stylesheet" type="text/css" href="<c:url value="/dhtmlx/dhtmlx.css"/>">
    <link rel="stylesheet" type="text/css"
          href="<c:url value="/dhtmlx/layout/codebase/skins/dhtmlxlayout_dhx_skyblue.css"/>">
    <link rel="stylesheet" type="text/css"
          href="<c:url value="/dhtmlx/windows/codebase/skins/dhtmlxwindows_dhx_skyblue.css"/>">
    <link rel="stylesheet" type="text/css"
          href="<c:url value="/dhtmlx/toolbar/codebase/skins/dhtmlxtoolbar_dhx_skyblue.css"/>">

    <script type="text/javascript" src="<c:url value="/dhtmlx/layout/codebase/dhtmlxcommon.js"/>"></script>
    <script type="text/javascript" src="<c:url value="/dhtmlx/dhtmlx.js"/>"></script>
    <script type="text/javascript" src="<c:url value="/dhtmlx/layout/codebase/dhtmlxlayout.js"/>"></script>
    <script type="text/javascript" src="<c:url value="/dhtmlx/toolbar/codebase/dhtmlxtoolbar.js"/>"></script>
    <script type="text/javascript" src="<c:url value="/dhtmlx/layout/codebase/dhtmlxcontainer.js"/>"></script>
    <script type="text/javascript" src="<c:url value="/javascript/ajax.js"/>"></script>
    <style>
        .infotable {
            border-right: 5px #F7F7FF solid;
            border-top: 5px #F7F7FF solid;
            border-bottom: 5px #F7F7FF solid;
            background-color: #F7F7FF;
            table-layout: fixed;
        }

        .infotableborder {
            border-left: 1px #9CBEE7 solid;
            border-right: 1px #9CBEE7 solid;
            border-top: 1px #9CBEE7 solid;
            border-bottom: 1px #9CBEE7 solid;
        }

        .contexticon {
            border-right: 1px #9CBEE7 solid;
        }
    </style>
    <script type="text/javascript">

        var myToolbar;
        function doOnLoad() {
            myToolbar = new dhtmlXToolbarObject({
                parent: "toolbarObj"
            });

            myToolbar.setIconsPath("<c:url value="/images/icons/" />");
            myToolbar.setSkin('dhx_skyblue');
            <c:if test="${productOrder.pendingReview}">
            myToolbar.addButton("btnReviewOrder", 0, "&nbsp;Review Order", "document_ok.gif", "document_ok.gif");
            myToolbar.setItemToolTip('btnReviewOrder', 'Review this request');
            </c:if>
            <c:if test="${productOrder.pendingApproval}">
            myToolbar.addButton("btnAuthorizeOrder", 0, "&nbsp;Approve Order", "document_ok.gif", "document_ok.gif");
            myToolbar.setItemToolTip('btnAuthorizeOrder', 'Authorise this order');
            </c:if>
            myToolbar.addSeparator("sep1", 1);
            myToolbar.addButton("btnClose", 2, "&nbsp;Close", "button_close.gif", "button_close.gif");
            myToolbar.setItemToolTip('btnClose', 'Close this window');
            myToolbar.attachEvent("onClick", onButtonClick);
        }


        function onButtonClick(buttonId) {

            switch (buttonId) {
                case 'btnAuthorizeOrder' :{
                    authorizeOrder();
                }
                    break;
                case 'btnReviewOrder' :{
                    reviewedOrder();
                }
                    break;
                case 'btnClose' :{
                   parent.loadNoContext();
                }
                    break;

            }
        }

        function authorizeOrder(){
            document.getElementById("action").value='${approvalGranted}';
            submitForm();
        }

        function reviewedOrder(){

            document.getElementById("action").value='${reviewApproved}';
            submitForm();
        }

        //1. Update request to AUTHORIZED state
        //2. StockManager then converts into Loading Order
        //3. Loading Order is in a state of PENDING-COLLECTION
        function submitForm() {
            var actionValue = document.getElementById("action").value;
            var srcLocationId = document.getElementById("srcLocationId").value;

            var url = '<c:url value="actions/actionAuthorizeOrder.jsp"/>?srcLocationId='+srcLocationId+'&productOrderId=${productOrder.productOrderId}&action='+actionValue;
            var ajaxRequest = GetBrowserXMLHttpRequest();
            // Create a function that will receive data sent from the server
            ajaxRequest.onreadystatechange = function () {
                if (ajaxRequest.readyState == 4) {
                    parent.refreshGrid();
                }
            };
            if(srcLocationId>0) {
                ajaxRequest.open("GET", url, true);
                ajaxRequest.send(null);
            }else{
                alert("Please select a location that the product is to be sourced from.");
            }

        }

    </script>


</head>
<c:url var="iconBase" value="/images"/>
<sql:setDataSource dataSource="jdbc/ads"/>
<sql:query var="transferFromResultSet">
    SELECT l.locationName, l.locationId, organizationCode
    FROM locations l, organizations o
    where l.parentOrganizationId = ?
    and l.locationId <> ?
    and o.organizationId = l.parentOrganizationId
    order by l.locationName
    <sql:param value="${currentUser.organizationId}"/>
    <sql:param value="${currentUser.locationId}"/>
</sql:query>
<body onload="doOnLoad();" style="cursor:default" background="<c:url value="/images/body_white.gif"/>" leftmargin="0" topmargin="0"
      marginwidth="0" marginheight="0">
<div id="toolbarObj"></div>
<input type="hidden" id="productOrderId" name="productOrderId" value="${productOrder.productOrderId}"/>
<input type="hidden" id="action" name="action" value=""/>
<table class="infotableborder" width="100%" border="0" cellspacing="0" cellpadding="0">
    <tr>
        <td>
            <table class="infotable" width="100%" border="0" cellspacing="0" cellpadding="2">
                <tr>
                    <td valign="top" width="40"><img src="<c:url value="/images/icons/biginfo.gif"/>" width="30"
                                                     height="22"></td>
                    <td width="100%"><b> Order # ${productOrderId} details.</b></td>
                </tr>
                <tr>
                    <td valign="top" colspan="2">
                        <BR>
                        <ul>
                            <b>Order #: ${productOrderId}</b>
                            <hr/>
                            <li>&nbsp;&nbsp;Product: ${productOrder.input.inputName}</li>
                            <li>&nbsp;&nbsp;Volume: ${productOrder.qty}</li>
                            <li>&nbsp;&nbsp;Ordered by: ${productOrder.orderedBy.firstName}
                                ${productOrder.orderedBy.lastName}</li>
                            &nbsp;&nbsp;Order From: ${productOrder.dealerLocation.locationName},
                            ${productOrder.dealerLocation.townName}
                            <li>&nbsp;&nbsp;Status: ${productOrder.productOrderStatus.readableValue}</li>
                            <li>&nbsp;&nbsp;Order Date: ${formattedRequestDate}</li>
                        </ul>
                    </td>
                </tr>
                <tr>
                    <TD colspan="2">
                        <hr/>
                    </TD>

                </tr>

                <tr>
                    <td  align="left" colspan="2">
                        <label for="srcLocationId">Source Location:<em><font
                                color="red">*</font></em></label>
                        <select id="srcLocationId"
                                name="srcLocationId"
                                size="1"
                                tabindex="2">
                            <option value="-1" selected>Select Source Location</option>
                            <c:forEach items="${transferFromResultSet.rows}" var="data">
                                <option value="${data.locationId}">${data.organizationCode} | ${data.locationName}</option>
                            </c:forEach>
                        </select>
                    </td>
                </tr>
                <tr>
                    <td colspan="2">
                        &nbsp;&nbsp;Destination Location: ${productOrder.dealerLocation.locationName},
                        ${productOrder.dealerLocation.townName}
                    </td>
                </tr>
            </table>
        </td>
    </tr>
</table>
<br>
</body>
