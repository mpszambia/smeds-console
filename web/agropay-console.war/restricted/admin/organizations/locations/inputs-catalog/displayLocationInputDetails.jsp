<%@ page import="com.ads.agropay.console.services.ConsoleApplicationCore" %>
<%@ page import="com.ads.agropay.persistence.views.LocationInput" %>
<%@ page contentType="text/html" %>

<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt" %>

<%
    Long locationInputId = Long.valueOf(request.getParameter("locationInputId"));
    LocationInput locationInput = ConsoleApplicationCore.getInstance().getInputsResource().getLocationInput(locationInputId).getPayload();
    pageContext.setAttribute("locationInput", locationInput);
    session.setAttribute(LocationInput.class.getName(), locationInput);


%>

<head>
    <title>No Context</title>
    <link rel=stylesheet href="<c:url value="/css/applicationStyle.css"/>" type="text/css">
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
    <link rel="stylesheet" type="text/css" href="<c:url value="/dhtmlx/dhtmlx.css"/>">
    <link rel="stylesheet" type="text/css" href="<c:url value="/dhtmlx/windows/codebase/dhtmlxwindows.css"/>">
    <link rel="stylesheet" type="text/css"
          href="<c:url value="/dhtmlx/windows/codebase/skins/dhtmlxwindows_dhx_skyblue.css"/>">

    <script src="<c:url value="/dhtmlx/codebase/dhtmlxcommon.js"/>"></script>
    <script src="<c:url value="/dhtmlx/dhtmlx.js"/>"></script>
    <script type="text/javascript" src="<c:url value="/dhtmlx/layout/codebase/dhtmlxlayout.js"/>"></script>
    <script src="<c:url value="/dhtmlx/codebase/dhtmlxcontainer.js"/>"></script>
    <script src="<c:url value="/dhtmlx/windows/codebase/dhtmlxwindows.js"/>"></script>
    <script type="text/javascript" language="javascript" src="<c:url value="/javascript/scripts.js"/>"></script>
    <script type="text/javascript" language="javascript"
            src="<c:url value="/javascript/dhtml-form-scripts.js"/>"></script>
    <script type="text/javascript" src="<c:url value="/javascript/ajax.js"/>"></script>
    <link rel="stylesheet" type="text/css" href="<c:url value="/dhtmlx/datagrid/codebase/dhtmlxgrid.css"/>">
    <link rel="stylesheet" type="text/css"
          href="<c:url value="/dhtmlx/datagrid/codebase/skins/dhtmlxgrid_dhx_skyblue.css"/>">
    <link rel="stylesheet" type="text/css"
          href="<c:url value="/dhtmlx/datagrid/codebase/ext/dhtmlxgrid_pgn_bricks.css"/>">

    <script type="text/javascript" src="<c:url value="/dhtmlx/codebase/dhtmlxcommon.js"/>"></script>
    <script type="text/javascript" src="<c:url value="/dhtmlx/datagrid/codebase/dhtmlxgrid.js"/>"></script>
    <script type="text/javascript" src="<c:url value="/dhtmlx/datagrid/codebase/dhtmlxgridcell.js"/>"></script>
    <script type="text/javascript"
            src="<c:url value="/dhtmlx/datagrid/codebase/excells/dhtmlxgrid_excell_combo.js"/>"></script>
    <script type="text/javascript"
            src="<c:url value="/dhtmlx/datagrid/codebase/excells/dhtmlxgrid_excell_grid.js"/>"></script>
    <script type="text/javascript" src="<c:url value="/dhtmlx/datagrid/codebase/ext/dhtmlxgrid_start.js"/>"></script>
    <script type="text/javascript" src="<c:url value="/dhtmlx/datagrid/codebase/ext/dhtmlxgrid_pgn.js"/>"></script>
    <script type="text/javascript" src="<c:url value="/dhtmlx/datagrid/codebase/ext/dhtmlxgrid_pgn.js"/>"></script>

    <script src="http://maps.googleapis.com/maps/api/js"></script>

    <script type="text/javascript">

        var dhtmlxWin, dhxWins;

        function doOnLoad() {
        }




        function moduleProgressOn() {
            //parent is sub_confirmations.jsp
            parent.moduleProgressOn();
        }

        function moduleProgressOff() {
            //parent is sub_confirmations.jsp
            parent.moduleProgressOff();
        }

        function launchDHXWindow(w, h, srcURL, resizable, title) {

            dhxWins = new dhtmlXWindows();
            dhtmlxWin = dhxWins.createWindow("launchWinDialog", 0, 0, w, h);
            dhtmlxWin.attachURL(srcURL);
            dhtmlxWin.setText(title);
            dhtmlxWin.button("park").hide();
            dhtmlxWin.centerOnScreen();
            if (resizable) {
                dhtmlxWin.allowResize();
            }else{
                dhtmlxWin.denyResize();
            }
        }


        function closeEditWindow(reload) {
            if (dhtmlxWin) {
                dhtmlxWin.close();
            }
            if (reload) {
               parent.refresh();
            }
        }
    </script>

</head>
<c:url var="iconBase" value="/images"/>
<body onload="doOnLoad();" style="cursor:default; background-color:#e6f5fb;"
      background="<c:url value="/images/body_white.gif"/>" marginwidth="0" marginheight="0">
<input type="hidden" id="tempField" name="tempField" value="0"/>
<table class="infotableborder" width="100%" border="0" cellspacing="0" cellpadding="0">
    <tr>
        <td>
            <table class="infotableborder" width="100%" border="0" cellspacing="0" cellpadding="0">
                <tr>
                    <td>
                        <table class="infotable" width="100%" border="0" cellspacing="0" cellpadding="2">
                            <tr>
                                <td valign="top" width="40"><img src="<c:url value="/images/icons/biginfo.gif"/>"
                                                                 width="30"
                                                                 height="22"></td>
                                <td colspan="4" width="100%"><b>${locationInput.input.inputName} details.</b></td>
                            </tr>
                            <tr>
                                <td>&nbsp;</td>
                                <td valign="top" colspan="4">
                                    <b>Description:</b>&nbsp; ${locationInput.input.inputDescription}
                                </td>
                                <td>&nbsp;</td>
                            </tr>
                            <tr>
                                <td>&nbsp;</td>
                                <td valign="top" colspan="4">
                                    <b>MSRP:</b>&nbsp;K<fmt:formatNumber value="${locationInput.input.unitPrice}"
                                                                         minFractionDigits="2"/>
                                </td>
                                <td>&nbsp;</td>
                            </tr>
                            <tr>
                                <td>&nbsp;</td>
                                <td valign="top" colspan="4">
                                    <b>Distributor Price:</b>&nbsp;K<fmt:formatNumber
                                        value="${locationInput.locationPrice}" minFractionDigits="2"/>
                                </td>
                                <td>&nbsp;</td>
                            </tr>
                            <tr>
                                <td>&nbsp;</td>
                                <td><a onclick="parent.launchInputPriceEditDialog(300, 180, '<c:url
                                        value="editLocationInputDialog.jsp"/>', 0, 'Edit ${locationInput.input.inputName}');"
                                       title="Edit ${locationInput.input.inputName} details">
                                    Edit ${locationInput.input.inputName}</a></td>
                                <td>&nbsp;</td>
                            </tr>
                        </table>
                    </td>
                </tr>
            </table>
        </td>
    </tr>
</table>
</body>
