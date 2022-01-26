<%@ page import="com.ads.agropay.console.services.ConsoleApplicationCore" %>
<%@ page import="com.ads.agropay.persistence.views.Input" %>
<%@ page import="com.ads.agropay.persistence.views.InputCatalog" %>
<%@ page import="com.ads.agropay.persistence.views.Organization" %>
<%@ page contentType="text/html" %>

<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt" %>

<%
    Input input = (Input) session.getAttribute(Input.class.getName());
    InputCatalog inputCatalog = (InputCatalog) session.getAttribute(InputCatalog.class.getName());
    if(input.isInCatalog()) {
        Organization inputSupplier = input.getAgroInputSupplier();
        Organization distributor = ConsoleApplicationCore.getInstance().getOrganizationResource().getOrganizationById(inputCatalog.getDistributorId()).getPayload();
        pageContext.setAttribute("inputCatalog", inputCatalog);
        pageContext.setAttribute("inputSupplier", inputSupplier);
        pageContext.setAttribute("distributor", distributor);
        session.setAttribute("distributor", distributor);
    }
    String persistenceURL = null;
    persistenceURL = ConsoleApplicationCore.getInstance().generateApplicationExternalAddress(request);
    pageContext.setAttribute("persistenceURL", persistenceURL);
    pageContext.setAttribute("input", input);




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
            }else {
                dhtmlxWin.denyResize();
            }
        }


        function closeEditWindow(reload) {
            if (dhtmlxWin) {
                dhtmlxWin.close();
            }
            if (reload) {
                location.reload();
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
                                <td colspan="4" width="100%"><b>${input.inputName} details.</b></td>
                            </tr>
                            <tr>
                                <td>&nbsp;</td>
                                <td valign="top" colspan="4">
                                    <b>Description:</b>&nbsp; ${input.inputDescription}
                                </td>
                                <td>&nbsp;</td>
                            </tr>
                            <tr>
                                <td>&nbsp;</td>
                                <td valign="top" colspan="4">
                                    <b>Manufacturer:</b>&nbsp; ${inputSupplier.organizationName}
                                </td>
                                <td>&nbsp;</td>
                            </tr>
                            <tr>
                                <td>&nbsp;</td>
                                <td valign="top" colspan="4">
                                    <b>MSRP:</b>&nbsp;K<fmt:formatNumber value="${input.unitPrice}"
                                                                         minFractionDigits="2"/>
                                </td>
                                <td>&nbsp;</td>
                            </tr>
                            <c:if test="${input.inCatalog}">
                                <tr>
                                    <td>&nbsp;</td>
                                    <td valign="top" colspan="4">
                                        <b>Catalog Distributor:</b>&nbsp; ${distributor.organizationName}
                                    </td>
                                    <td>&nbsp;</td>
                                </tr>
                                <tr>
                                    <td>&nbsp;</td>
                                    <td valign="top" colspan="4">
                                        <b>Distributor Price:</b>&nbsp;K<fmt:formatNumber
                                            value="${inputCatalog.catalogPrice}" minFractionDigits="2"/>
                                    </td>
                                    <td>&nbsp;</td>
                                </tr>
                                <tr>
                                    <td>&nbsp;</td>
                                    <td colspan="4"><a onclick="parent.launchDHXProductEditWindow(700, 450, 0, 'Edit ${input.inputName}');"
                                                       title="Edit ${input.inputName} details">
                                        Edit ${input.inputName} Catalog Price</a></td>
                                    <td>&nbsp;</td>
                                </tr>
                            </c:if>
                        </table>
                    </td>
                    <td width="50%">
                        <table><img style="width: 25%" alt="Missing Image" src="${persistenceURL}${input.imageUri}"/></table>
                    </td>
                </tr>
            </table>

        </td>
    </tr>
</table>
</body>
