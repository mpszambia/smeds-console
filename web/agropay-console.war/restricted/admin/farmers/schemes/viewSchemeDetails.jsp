<%@ page import="com.ads.agropay.console.services.ConsoleApplicationCore" %>
<%@ page import="com.ads.agropay.persistence.views.Scheme" %>
<%@ page contentType="text/html" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt" %>
<%
    Long schemeId = Long.valueOf(request.getParameter("schemeId"));
    Scheme scheme  = ConsoleApplicationCore.getInstance().getSchemeResource().getById(schemeId).getPayload();
    pageContext.setAttribute("scheme",scheme);
%>
<html>
<head>
    <title>No Context</title>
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
    <link rel=stylesheet href="<c:url value="/css/applicationStyle.css"/>" type="text/css">
    <script type="text/javascript" language="javascript" src="<c:url value="/javascript/scripts.js"/>"></script>
    <script type="text/javascript" language="javascript" src="<c:url value="/javascript/util.js"/>"></script>
    <link rel="stylesheet" type="text/css"
          href="<c:url value="/dhtmlx/toolbar/codebase/skins/dhtmlxtoolbar_dhx_skyblue.css"/>">
    <link rel="stylesheet" type="text/css" href="<c:url value="/dhtmlx/windows/codebase/dhtmlxwindows.css"/>">
    <link rel="stylesheet" type="text/css"
          href="<c:url value="/dhtmlx/windows/codebase/skins/dhtmlxwindows_dhx_skyblue.css"/>">

    <script type="text/javascript" src="<c:url value="/dhtmlx/codebase/dhtmlxcommon.js"/>"></script>
    <script type="text/javascript" src="<c:url value="/dhtmlx/toolbar/codebase/dhtmlxtoolbar.js"/>"></script>
    <script type="text/javascript" src="<c:url value="/dhtmlx/codebase/dhtmlxcontainer.js"/>"></script>
    <script type="text/javascript" src="<c:url value="/dhtmlx/windows/codebase/dhtmlxwindows.js"/>"></script>
    <script type="text/javascript" src="<c:url value="/dhtmlx/windows/codebase"/>"></script>
    <script type="text/javascript" src="<c:url value="/javascript/ajax.js"/>"></script>
    <script type="text/javascript" src="<c:url value="/javascript/submission.js"/>"></script>
    <script type="text/javascript" src="<c:url value="/javascript/scripts.js"/>"></script>
    <script language="javascript" src="<c:url value="/javascript/gen_Validatorv31.js"/>"></script>
    <script language="javascript" src="<c:url value="/javascript/popcalendar.js"/>"></script>

</head>
<c:url var="iconBase" value="/images"/>
<body style="cursor:default" background="<c:url value="/images/body_white.gif"/>" leftmargin="0" topmargin="0"
      marginwidth="0" marginheight="0">
<%--Setup toolbar container--%>
<div id="toolBarObj"></div>
<%-- End toolbar container--%>
<table class="infotableborder" width="100%" border="0" cellspacing="0" cellpadding="0">
    <tr>
        <td>
            <table class="infotable" width="100%" border="0" cellspacing="0" cellpadding="2">
                <tr>
                    <td valign="top" width="24"><img src="<c:url value="/images/icons/biginfo.gif"/>" width="24"
                                                     height="24"></td>
                    <td width="100%"><b>Scheme ${scheme.schemeName} Details.</b></td>
                </tr>
                <tr>
                    <td align="left" id="MessageBoard" valign="top" colspan="2"></td>
                </tr>
                <tr>
                    <td valign="top" colspan="2">
                        <b>Scheme Commodity: ${scheme.schemeCommodity.commodityName}</b>
                    </td>
                </tr>
                <tr>
                    <td valign="top" colspan="2">
                        <b>Scheme Allocation</b>
                    </td>
                </tr>
                <tr>
                    <td></td>
                    <td>
                        <table width="100%" style="background-color: #e8e8e8;">
                            <tr>
                                <td valign="top" >
                                    <b>Input</b>
                                </td>
                                <td valign="top" >
                                    <b>Scheme Price</b>
                                </td>
                            </tr>
                            <c:forEach items="${scheme.schemeInputs}" var="schemeInput">
                                <tr>
                                    <td valign="top">
                                        &nbsp;&nbsp;${schemeInput.input.inputName}
                                    </td>
                                    <td valign="top">
                                        &nbsp;&nbsp; K<fmt:formatNumber value="${schemeInput.schemeCost}" minFractionDigits="2"/>
                                    </td>
                                </tr>
                            </c:forEach>
                        </table>
                    </td>
                </tr>
            </table>
        </td>
    </tr>

</table>
<br>
</body>
</html>
