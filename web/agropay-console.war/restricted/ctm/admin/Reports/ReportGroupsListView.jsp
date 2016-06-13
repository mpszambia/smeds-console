<%@ page import="com.mps.transfers.domain.business.ReportController" %>
<%@ page import="com.mps.transfers.domain.model.views.ReportGroup" %>
<%@ page import="java.util.ArrayList" %>
<%@ page contentType="text/html" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="sql" uri="http://java.sun.com/jsp/jstl/sql" %>

<%@ taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt" %>
<%@ taglib prefix="cookie" uri="mps-cookie" %>


<%
    long reportGroupCount = 0;
    ArrayList<ReportGroup> reportGroups = new ArrayList<ReportGroup>();
    try {
        reportGroups = ReportController.getInstance().getReportGroups("");
        reportGroupCount = reportGroups.size();
    } catch (Exception ex) {
        ex.printStackTrace();
    }

    pageContext.setAttribute("reportGroupCount", reportGroupCount);
    pageContext.setAttribute("reportGroups", reportGroups);
%>


<c:choose>
    <c:when test="${empty param.position}">
        <c:set var="position" value="0"/>
    </c:when>
    <c:otherwise>
        <c:set var="position" value="${param.position}"/>
    </c:otherwise>
</c:choose>
<c:set var="limit" value="10"/>


<html>
<head>
    <title>Report Groups Listing</title>
    <link rel=stylesheet href="<c:url value="/css/applicationStyle.css"/>" type="text/css">
    <style>
        .nameoff {
            margin: 0;
            background: #DBE9E9;
            border-left: 0pt gray solid;
            border-right: 0pt gray solid;
            border-bottom: 0pt gray solid;
            border-top: 0pt gray solid;
            cursor: hand;
        }

        .nameon {
            margin: 0;
            background: #9CBEE7;
            border-left: 0pt gray solid;
            border-right: 0pt gray solid;
            border-bottom: 0pt gray solid;
            border-top: 0pt gray solid;
            cursor: hand;
        }

        .tableoff {
            padding: 0;
            background: #F7F7F7;
            border: 0;
            border-left: 1pt white solid;
            border-right: 1pt white solid;
            border-bottom: 1pt white solid;
            border-top: 1pt white solid;
        }

        .tableon {
            padding: 0;
            background: #F7F7F7;
            border-left: 1pt #9CBEE7 solid;
            border-right: 1pt #9CBEE7 solid;
            border-bottom: 1pt #9CBEE7 solid;
            border-top: 1pt #9CBEE7 solid;
        }

        .searchbar {
            border-left: 1px white solid;
            border-right: 1px black solid;
            border-top: 1px white solid;
            border-bottom: 1px black solid;
            background-color: #E1F0F5;
        }
    </style>
    <script language="javascript" src="<c:url value="/javascript/ToolBarButtons.js"/>"></script>
    <script language="javascript" src="<c:url value="/javascript/MenuBar.js"/>"></script>
    <script language="javascript" src="<c:url value="/javascript/Cookies.js"/>"></script>
    <script language="javascript" src="<c:url value="/javascript/ToolsGlobalInclude.js"/>"></script>
    <script language="javascript" src="<c:url value="/javascript/browser.js"/>"></script>
    <script language="javascript" src="<c:url value="/javascript/util.js"/>"></script>
    <script language="javascript" src="<c:url value="/javascript/alttxt.js"/>"></script>

    <script language="javascript">
        var lastel = null;


        /******************************************/
        function toggle(src) {
            var codeframe = document.getElementById("codeframe");
            var el = document.getElementById(src);
            if (el.style.display == "none") {
                el.style.display = "block";
                codeframe.src = "SetToggles.jsp?box=" + el.id + "&val=0";
            }
            else {
                el.style.display = "none";
                codeframe.src = "SetToggles.jsp?box=" + el.id + "&val=1";
            }
        }

        /******************************************/
        function showReportGroup(groupId) {

            var htmlUrl;
            htmlUrl = "EditReportGroup.jsp?action=update&groupId=" + groupId;
            parent.frames["iframe2"].document.location = htmlUrl;

        }

        /******************************************/
        function getTable(el) {
            temp = el;
            while ((temp != null)) {
                if (temp.tagName == "TABLE")
                    el = temp;
                temp = temp.parentElement;
            }
            return el;
        }

        /******************************************/
        function getReal(el) {
            temp = el;
            while ((temp != null) && (temp.tagName != "TABLE")) {
                if (temp.tagName == "TD")
                    el = temp;
                temp = temp.parentElement;
            }
            return el;
        }
        /******************************************/
        function pick(el) {
            if (lastel != null) {
                if (lastel == el)
                    return false;
                getReal(lastel).className = "nameoff";
                getTable(lastel).className = "tableoff";
            }
            lastel = el;

            getReal(el).className = "nameon";
            getTable(el).className = "tableon";

            <%-- parent.frames["iframe2"].document.location.replace('../ViewActionStatus.jsp?id='+contactID);--%>
        }
        /******************************************/

        var loadedfully = false;
        /******************************************/
        function fResize() {
            if (loadedfully) {
                var w = document.body.clientWidth;
                var h = document.body.clientHeight;

                var iBodyHeight = (h - 28);
                var iBodyWidth = (w);
                if (document.getElementById("divFooter")) {
                    document.getElementById("divFooter").style.display = "block";

                    if (h > 0) {
                        document.getElementById("divBody").style.height = iBodyHeight;
                        document.getElementById("divBody").style.width = iBodyWidth;
                    }
                }
            }
        }

        /******************************************/
        function btnnext() {
            window.location.replace('ReportGroupsListView.jsp?position=<c:out value="${position+limit}"/>');
        }
        /******************************************/
        function btnprevious() {
            window.location.replace('ReportGroupsListView.jsp?position=<c:out value="${position-limit}"/>');
        }

        function displayNewGroupForm() {
            parent.document.getElementById("iframe2").src = "EditReportGroup.jsp?action=new";
        }

    </script>
</head>
<c:url var="iconBase" value="/images"/>
<body background="<c:url value="/images/body_fill.gif"/>" onkeydown="parent.CheckKey(window.event.keyCode)"
      onresize="fResize()" style="cursor:default; margin:0px;background-color:#ffffff" scroll="no">

<sql:query var="dBCount">
select count(*) as reportCount from canned_report_groups
</sql:query>
<c:set var="rowCount" value="${reportGroupCount}"/>
<c:url var="iconDir" value="/images"/>
<%--  end old format --%>
<%--   new format starts here--%>
<div id="divBody" style="position:static; overflow:auto; height:0px; width:100%; border: 0px; margin: 0px;">
    <table class="tblHeader" id="ListHeader" border="0" cellspacing="0" cellpadding="0">
        <tr class="tblHeader">
            <td align="center"><b> Report Groups</b></td>
        </tr>
    </table>
    <div style="position:static; overflow:none; height:0px; width:100%; border: 0px; margin: 4px;">
        <c:choose>
            <c:when test="${rowCount == 0}">
                <div align="center"><br>No Report Groups to display.</div>
            </c:when>
            <c:otherwise>
                <c:forEach items="${reportGroups}" var="reportData">
                    <c:set var="reportGroup" value="${reportData.groupName}"/>
                    <c:set var="reportDesc" value="${reportData.groupDescription}"/>
                    <table class="tableoff" align="center" width="100%" cellspacing="0" cellpadding="0" border="0">
                        <tr>
                            <td>
                                <table width="100%" border="0" cellspacing="2" cellpadding="0">
                                    <tr title="Click to edit ${reportGroup}" align="left" class="nameoff"
                                        onclick="showReportGroup('${reportData.groupId}');pick(event.srcElement);">
                                        <td width="90%">
                                            <b>${reportGroup}&nbsp;
                                        </td>
                                    </tr>
                                    <tr>
                                        <td width="90%">
                                                ${reportDesc}
                                        </td>
                                    </tr>
                                </table>
                            </td>
                        </tr>
                    </table>
                    <br>
                </c:forEach>
            </c:otherwise>
        </c:choose>
    </div>
</div>
<%--new format end here--%>
<div id="divFooter" height="25" style="display:none;width:100%">
    <table width="100%" height="1" border="0" cellspacing="0" cellpadding="0" style="border-top:1px gray solid">
        <tr>
            <td>
                <table id=toolbar cellspacing="0" width="100%">
                    <tr>
                        <td align="center">
                            <table cellspacing="0" width="100%">
                                <tr>
                                    <td width="8" class="ToolBarButtons" id=btnprevious
                                        onaction="javascript:btnprevious();" title="View Previous Items"><img
                                            src="<c:url value="/images/icons/button_arrowleft.gif"/>" align="absmiddle"
                                            width="16" height="20"></td>
                                    <td><img src="<c:url value="/images/icons/button_seperator.gif"/>" align="absmiddle"
                                             width="12" height="20"></td>
                                    <td class="toolBarButton" id=btnNew onaction="displayNewGroupForm();"><img
                                            src="<c:url value="/images/icons/magic-wand.gif"/>" title="Create New Group"
                                            align="absmiddle" width="16" height="20">&nbsp;</td>
                                    <td><img src="<c:url value="/images/icons/button_seperator.gif"/>" align="absmiddle"
                                             width="12" height="20"></td>
                                    <td>
                                        <center>&nbsp;&nbsp;<b>
                                            <c:choose>
                                            <c:when test="${position + limit >= rowCount}">
                                                <c:set var="topvalue" value="${rowCount}"/>
                                            </c:when>
                                            <c:otherwise>
                                                <c:set var="topvalue" value="${position + limit}"/>
                                            </c:otherwise>
                                            </c:choose>
                                            <c:choose>
                                            <c:when test="${rowCount == 0}">
                                            (0 - 0) of 0&nbsp;&nbsp;
                                            </c:when>
                                            <c:otherwise>
                                            (<c:out value="${position + 1}"/> - <c:out value="${topvalue}"/>) of <c:out
                                                value="${rowCount}"/>&nbsp;&nbsp;
                                            </c:otherwise>
                                            </c:choose>
                                        </center>
                                    </td>
                                    <td><img src="<c:url value="/images/icons/button_seperator.gif"/>" align="absmiddle"
                                             width="12" height="20"></td>
                                    <td width="8" class="ToolBarButtons" id=btnnext onaction="javascript:btnnext();"
                                        title="View Next Items"><img
                                            src="<c:url value="/images/icons/button_arrowright.gif"/>" align="absmiddle"
                                            width="16" height="20">
                                    </td>
                                </tr>
                            </table>
                        </td>
                    </tr>
                </table>
            </td>
        </tr>
    </table>
</div>

<script>
    var btnPrevious = document.getElementById("btnprevious");
    var btnNext = document.getElementById("btnnext");
    var btnNew = document.getElementById("btnNew");
    createButton(btnPrevious);
    createButton(btnNext);
    createButton(btnNew);
    btnNew.setEnabled(true);
    btnPrevious.setEnabled(false);
    btnNext.setEnabled(false);
    <c:choose>
    <c:when test="${rowCount > 0}" >
    <c:if test="${position + 1 > 1}" >
    btnPrevious.setEnabled(true);
    </c:if>
    <c:if test="${topvalue < rowCount}" >
    btnNext.setEnabled(true);
    </c:if>
    </c:when>
    </c:choose>
    loadedfully = true;
    fResize();
</script>
<%--    an invisible frame to handle form collapse--%>
<c:set var="iFrameSrc" value="/html/blank.html"/>
<iframe name="codeframe" id="codeframe" src="<c:url value="${iFrameSrc}" />"
        style="position: absolute; top: 0px; left: 0px; width: 0; height: 0; display:none"></iframe>
<jsp:include page="/html/footer.html"/>
