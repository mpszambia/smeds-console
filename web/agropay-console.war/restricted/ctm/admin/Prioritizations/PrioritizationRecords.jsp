<%@ page contentType="text/html" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="sql" uri="http://java.sun.com/jsp/jstl/sql" %>

<%@ taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt" %>
<%@ taglib prefix="html" uri="mps-html" %>
<%@ taglib prefix="cookie" uri="mps-cookie" %>

<c:set var="me" value="LocationVaultRecords.jsp"/>
<c:choose>
    <c:when test="${empty param.position}">
        <c:set var="position" value="0"/>
    </c:when>
    <c:otherwise>
        <c:set var="position" value="${param.position}"/>
    </c:otherwise>
</c:choose>
<c:set var="limit" value="20"/>
<html>
<head>
    <title>Location Records</title>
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
    <script type="text/javascript" src="<c:url value="/javascript/WindowTracking.js"/>"></script>
    <script language="javascript">
        var lastel = null;

        /******************************************/
        function showVaultRecord(locationName, recordId) {
            var htmlUrl;
            htmlUrl = "ViewVaultRecord.jsp?locationName=" + locationName + "&vaultId=" + recordId;
            parent.frames["iframe2"].document.location = htmlUrl;

        }

        function displaySearch() {
            launchWin(370, 150, "<c:url value="vault_search.jsp?locationId=${param.locationId}"/>", 0, document.frames["iframe1"]);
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
            window.location.replace('${me}?locationId=${param.locationId}&position=${position+limit}');
        }

        /******************************************/
        function btnprevious() {
            window.location.replace('${me}?locationId=${param.locationId}&position=${position-limit}');
        }

    </script>
</head>
<c:url var="iconBase" value="/images"/>
<body background="<c:url value="/images/body_fill.gif"/>" onkeydown="parent.CheckKey(window.event.keyCode)"
      onresize="fResize()" style="cursor:default; margin:0px;background-color:#ffffff" scroll="no">
<form id=frmSearch action="" method="post" target="_self">
    <input id="searchString" type="hidden" name="search">
    <input id="searchMode" type="hidden" name="searchMode">
</form>
<sql:setDataSource dataSource="${ads}"/>
<c:choose>
<c:when test="${!empty param.search}">
    <c:set var="query"
           value="select * from transfers_vault tv where tv.locationId = ${param.locationId} and transactionReference like ${param.search} order by vaultId desc"/>
    <c:set var="countQuery"
           value="select count(tv.vaultId) as rowCount from transfers_vault tv where tv.locationId = ${param.locationId} and transactionReference like ${param.search}"/>
<table class="searchbar" width="100%" border="0" cellpadding="0" cellspacing="0">
    <tr>
        <td width="100%">&nbsp;&nbsp;Results for Reference like '${param.search}'</td>
        <td title="Close the search pane" class="toolBarButton" id=btn_close
            onaction="window.location.replace('${me}');">
            <img width=16 height=16 src="<c:url value="/images/icons/button_close.gif"/>" align="absmiddle"></td>
    </tr>
</table>
<script> var btn = document.getElementById("btn_close");
createButton(btn);
btn.setEnabled(true); </script>
</c:when>
<c:otherwise>
    <c:set var="query"
           value="select * from transfers_vault tv where tv.locationId = ${param.locationId} order by vaultId desc"/>
    <c:set var="countQuery"
           value="select count(tv.vaultId) as rowCount from transfers_vault tv where tv.locationId = ${param.locationId}"/>
</c:otherwise>
</c:choose>
<sql:query var="vault_query" startRow="${position}" maxRows="${limit}">
    ${query}
</sql:query>
<sql:query var="vaultCount">
    ${countQuery}
</sql:query>
<c:forEach items="${vaultCount.rows}" var="rowCountData">
    <c:set var="rowCount" value="${rowCountData.rowCount}"/>
</c:forEach>
<c:url var="iconDir" value="/images"/>
<%--  end old format --%>
<%--   new format starts here--%>
<div id="divBody" style="position:static; overflow:auto; height:0px; width:100%; border: 0px; margin: 0px;">
    <table class="tblHeader" id="ListHeader" border="0" cellspacing="0" cellpadding="0">
        <tr class="tblHeader">
            <td align="center"><b>${param.locationName}&nbsp;Records</b></td>
        </tr>
    </table>
    <div style="position:static; overflow:none; height:0px; width:100%; border: 0px; margin: 4px;">
        <c:choose>
            <c:when test="${rowCount == 0}">
                <div align="center"><br>No vault records to display.</div>
            </c:when>
            <c:otherwise>
                <c:forEach items="${vault_query.rows}" var="vaultData">
                    <c:set var="vaultId" value="${vaultData.vaultId}"/>
                    <c:set var="transactionReference" value="${vaultData.transactionReference}"/>
                    <c:set var="time" value="${vaultData.transactionTime}"/>
                    <c:set var="amount" value="${vaultData.adjustmentAmount}"/>
                    <c:set var="type" value="${vaultData.adjustmentType}"/>
                    <c:set var="balance" value="${vaultData.availableCash}"/>
                    <table class="tableoff" align="center" width="100%" cellspacing="0" cellpadding="0" border="0">
                        <tr>
                            <td>
                                <table width="100%" border="0" cellspacing="2" cellpadding="0">
                                    <tr title="Click to view ${transactionReference}" align="left" class="nameoff"
                                        onclick="showVaultRecord('${param.locationName}','${vaultId}');pick(event.srcElement);">
                                        <td width="50%">
                                            <b>Reference:&nbsp;</b>${transactionReference}
                                        </td>
                                    </tr>
                                    <tr>
                                        <td width="90%">
                                            Time:&nbsp;<fmt:formatDate pattern="dd/MM/yy hh:mm:ss a" value="${time}"/>
                                        </td>
                                    </tr>
                                    <tr>
                                        <c:choose>
                                            <c:when test="${amount==0}">
                                                <c:set var="fractions" value="2"/>
                                            </c:when>
                                            <c:otherwise>
                                                <c:set var="fractions" value="0"/>
                                            </c:otherwise>
                                        </c:choose>
                                        <td width="90%">
                                            Adjustment:&nbsp;K<fmt:formatNumber minFractionDigits="${fractions}"
                                                                                value="${amount}"/> ${type eq '-'?"":type}
                                        </td>
                                    </tr>
                                    <tr>
                                        <c:choose>
                                            <c:when test="${balance==0}">
                                                <c:set var="fractions" value="2"/>
                                            </c:when>
                                            <c:otherwise>
                                                <c:set var="fractions" value="0"/>
                                            </c:otherwise>
                                        </c:choose>
                                        <td width="90%">
                                            Balance:&nbsp;K<fmt:formatNumber minFractionDigits="${fractions}"
                                                                             value="${balance}"/>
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
                                    <%--search button--%>
                                    <td width="20" class="ToolBarButtons" title="Search ror a record"
                                        alt="Search for a record" id=btnSearch onaction="displaySearch();"><img
                                            src="<c:url value="/images/icons/view.png"/>" align="absmiddle" width="16"
                                            height="20"></td>
                                    <%--end search button--%>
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
    var btnSearch = document.getElementById("btnSearch");
    if (btnPrevious) {
        createButton(btnPrevious);
        btnPrevious.setEnabled(false);
    }
    if (btnNext) {
        createButton(btnNext);
        btnNext.setEnabled(false);
    }

    if (btnSearch) {
        createButton(btnSearch);
        btnSearch.setEnabled(true);
    }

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
