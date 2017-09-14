<%@ page import="com.mps.payments.merchants.lwsc.console.services.ConsoleApplicationCore" %>
<%@ page import="com.mps.util.CurrencyFormatter" %>
<%@ page import="com.mps.utilipay.merchants.lwsc.dto.EODResponse" %>
<%@ page import="com.mps.utilipay.merchants.lwsc.dto.ReceiptCounter" %>
<%@ page import="com.mps.utilipay.merchants.lwsc.legacy.persistence.LWSCPayment" %>
<%@ page import="com.mps.utilipay.merchants.lwsc.legacy.persistence.LWSCPaymentChannel" %>
<%@ page import="java.text.DecimalFormat" %>
<%@ page import="java.text.SimpleDateFormat" %>
<%@ page import="java.util.Date" %>
<%@ page import="java.util.List" %>
<%@ page contentType="text/html" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="sql" uri="http://java.sun.com/jsp/jstl/sql" %>
<%@ taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt" %>

<c:set var="dateFormat" value="dd MMM yyyy"/>
<html>
<head>
	<title>MPS - View Channel</title>
	<link rel=stylesheet href="<c:url value="/css/applicationStyle.css"/>" type="text/css">
	<script language="javascript" src="<c:url value="/javascript/ToolsGlobalInclude.js"/>"></script>
	<script language="javascript" src="<c:url value="/javascript/ToolBarButtons.js"/>"></script>
	<style type="text/css">
		.findercontexttable {
			border-left: 10px #F7F7FF solid;
			border-top: 5px #F7F7FF solid;
			border-bottom: 5px #F7F7FF solid;
			background-color: #F7F7FF;
		}

		.modulecontexttable {
			border-left: 0px #F7F7FF solid;
			border-top: 0px #F7F7FF solid;
			border-bottom: 0px #F7F7FF solid;
			background-color: #F7F7FF;
		}

		.findercontexttableborder {
			border: 1px solid #9CBEE7;

		}
	</style>
	<script type="text/javascript" language="javascript" src="<c:url value="/javascript/WindowTracking.js"/>"></script>
	<script type="text/javascript" language="javascript" src="<c:url value="/javascript/Alerts.js"/>"></script>
	<script type="text/javascript" language="javascript" src="<c:url value="/javascript/scripts.js"/>"></script>
	<script type="text/javascript" language="javascript">
		var alertPath = '<c:url value="/Dialogs/SystemDialog.jsp"/>';
		var userAccountId;
		var barr = new Array();
		window.onunload = new Function("closeWins();");

		function toggle(src) {
			var codeframe = parent.document.getElementById("codeframe");
			var el = document.getElementById(src);
			if (el.style.display == "none") {
				el.style.display = "block";
			}
			else {
				el.style.display = "none";
			}
		}

		function toggle2(src) {
			var codeFrame = document.getElementById(src);
			if (codeFrame != null) {
				var newState = (codeFrame.style.display == "none") ? "block" : "none";
				codeFrame.style.display = newState;
			}
		}

	</script>
</head>
<link rel="stylesheet" type="text/css" href="<c:url value="/dhtmlx/codebase/dhtmlx.css"/>">
<script src="<c:url value="/dhtmlx/codebase/dhtmlx.js"/>"></script>
<%
	long channelId = Long.valueOf(request.getParameter("channelId"));
	Date d1 = new Date();
	SimpleDateFormat df = new SimpleDateFormat("YYYY-MM-dd");
	String formattedDate = df.format(d1);


	LWSCPaymentChannel channel = ConsoleApplicationCore.getInstance().getPaymentChannelResource().getPaymentChannelById(channelId);
	ReceiptCounter receiptCounter = ConsoleApplicationCore.getInstance().getReceiptCounterResource().lookupReceiptRange(channel.getMerchantAccountNumber());
	//PaymentResponse snapshot = ConsoleApplicationCore.getInstance().getConsoleResource().getChannelSnapshot(channel.getMerchantAccountNumber());

	LWSCPayment lastLWSCPayment = ConsoleApplicationCore.getInstance().getPaymentResource().getLastPaymentByChannel(channel.getMerchantAccountNumber());
	EODResponse eodResponse = ConsoleApplicationCore.getInstance().getEodResource().generateEOD(channel.getMerchantAccountNumber(),formattedDate);

	//calculate available receipts
	long receiptsRemaining = Long.valueOf(receiptCounter.getCeiling()) - Long.valueOf(receiptCounter.getNextId());

	//calculate cash at hand
	List<LWSCPayment> payments = eodResponse.getLwscPayments();
	Double total = 0.00;
	DecimalFormat decimalFormat = new DecimalFormat("#.00");

	for (LWSCPayment payment : payments) {
		total =  total + Double.valueOf(payment.getAmount()) ;
	}
	decimalFormat.format(total);

	pageContext.setAttribute("channel",channel);
	pageContext.setAttribute("receiptCounter",receiptCounter);
	pageContext.setAttribute("receiptsRemaining", CurrencyFormatter.format(receiptsRemaining));
	pageContext.setAttribute("lastPayment", lastLWSCPayment);
	pageContext.setAttribute("cashAtHand", total);

%>

<script>

	var dhtmlxWin,dhxWins;



</script>
<body style="cursor:default" leftmargin="8" topmargin="8" marginwidth="0" marginheight="0">

<%--<div id="userInformation" style="position:absolute; width:100%; height:100%; overflow:auto">--%>
<table style="cursor: hand;" onClick="toggle('ViewChannelBox0');" width="100%" border="0" cellspacing="0" cellpadding="0">
	<tr>
		<td width="100%">
			<div id="oFilterDIV" style="position:relative; top:0; left:0; width:100%; padding:2px; font:bold 8pt arial; color:black;
    filter:progid:DXImageTransform.Microsoft.Gradient(GradientType=1, StartColorStr='#FFFFFF', EndColorStr='#9CBEE7')">
				Channel Information
			</div>
		</td>
		<td bgcolor="#9CBEE7"><img style="position: relative; top: 2;" src="<c:url value="/images/icons/toggle.gif"/>"
		                           width="17" height="18"></td>
	</tr>
</table>
<table id=ViewChannelBox0
       <c:if test="${cookie.ViewChannelBox0.value == 1}">style="display: none"</c:if> class="findercontexttableborder"
       width="100%" border="0" cellspacing="0" cellpadding="0">
	<tr>
		<td>
			<table class="findercontexttable" width="100%" border="0" cellspacing="0" cellpadding="2">
				<tr>
					<td>
						<b>${channel.channelName}</b>
					</td>
					<td rowspan="3" width="70" align="center" valign="top">
						<img src="<c:url value="/images/modIcons/user1_information.png"/>" width="48" height="48"
						     border="0"><br>
					</td>
				</tr>
				<tr>
					<td>
						&nbsp;
					</td>
				</tr>
				<tr>
					<td>
						<table border="0" cellspacing="0" cellpadding="2">
							<tr>
								<td>Channel Code:</td>
								<td>${channel.channelCode}</td>
							</tr>
							<tr>
								<td>Description:</td>
								<td>${channel.channelDescription}</td>
							</tr>
							<tr>
								<td>Terminal Id:</td>
								<td>${channel.merchantAccountNumber}</td>
							</tr>
							<tr>
								<td>Active:</td>
								<td>${channel.active?"Yes":"No"}</td>
							</tr>
						</table>
					</td>
				</tr>
			</table>
		</td>
	</tr>
</table>
<%--</div>--%>
<BR>

<%--<div id="adminTasks">--%>
	<table style="cursor: hand;" onClick="toggle('ViewChannelBox1');" width="100%" border="0" cellspacing="0"
	       cellpadding="0">
		<tr>
			<td width="100%">
				<div id="oFilterDIV" style="position:relative; top:0; left:0; width:100%; padding:2px; font:bold 8pt arial; color:black;
                            filter:progid:DXImageTransform.Microsoft.Gradient(GradientType=1, StartColorStr='#FFFFFF', EndColorStr='#9CBEE7')">
					Channel Snapshot
				</div>
			</td>
			<td bgcolor="#9CBEE7"><img style="position: relative; top: 2;"
			                           src="<c:url value="/images/icons/toggle.gif"/>"
			                           width="17" height="18"></td>
		</tr>
	</table>
	<table id=ViewChannelBox1 class="findercontexttableborder" width="100%" border="0" cellspacing="0" cellpadding="0">
		<tr>
			<td>
				&nbsp;
			</td>
		</tr>
		<tr>
			<td>
				<table border="0" cellspacing="0" cellpadding="2">
					<tr>
						<td>Receipt Range:</td>
						<td>${receiptCounter.floor} - ${receiptCounter.ceiling} </td>
					</tr>
					<tr>
						<td>Next Receipt:</td>
						<td>${receiptCounter.nextId}</td>
					</tr>
					<tr>
						<td>Available Receipts:</td>
						<td>${receiptsRemaining}</td>
					</tr>
					<tr>
						<td>Last Transaction:</td>
						<td>${lastPayment.transactionTime}</td>
					</tr>
					<tr>
						<td>Last User:</td>
						<td>${lastPayment.userName}</td>
					</tr>
					<tr>
						<td>Cash at Hand:</td>
						<td>${cashAtHand}</td>
					</tr>

				</table>
			</td>
		</tr>
	</table>
<%--</div>--%>
<%--<div id="adminTasks">--%>
<%--<form action="" id="adminTasksForm">
	<table style="cursor: hand;" onClick="toggle('ViewUserBox1');" width="100%" border="0" cellspacing="0"
		   cellpadding="0">
		<tr>
			<td width="100%">
				<div id="oFilterDIV" style="position:relative; top:0; left:0; width:100%; padding:2px; font:bold 8pt arial; color:black;
                            filter:progid:DXImageTransform.Microsoft.Gradient(GradientType=1, StartColorStr='#FFFFFF', EndColorStr='#9CBEE7')">
					Administrative Tasks
				</div>
			</td>
			<td bgcolor="#9CBEE7"><img style="position: relative; top: 2;"
									   src="<c:url value="/images/icons/toggle.gif"/>"
									   width="17" height="18"></td>
		</tr>
	</table>
	<table id=ViewUserBox1 class="findercontexttableborder" width="100%" border="0" cellspacing="0" cellpadding="0">
		<tr>
			<td>
				<table class="findercontexttable" width="100%" border="0" cellspacing="0" cellpadding="2">
					<tr>
						<td style="border-right: 1px #9CBEE7 solid;" width=20><img
								src="<c:url value="/images/icons/user1_information.gif"/>" width="16" height="16">
						</td>
						<td>&nbsp;<a onclick="launchDHXWindow(420, 290, 'EditUser.jsp?id=<c:out value="${param.id}"/>', 0, 'Edit User');" title="Edit/view the personal information for this user.">Edit
							Channel Information</a></td>
					</tr>

					<c:if test="${channel.active}">
						<tr>
							<td style="border-right: 1px #9CBEE7 solid;" width=20><img
									src="<c:url value="/images/icons/user1_lock.gif"/>" width="16" height="16">
							</td>
							<td>&nbsp;<a  href="ActionSetUserState.jsp?id=${param.id}&state=0" title="Remove this channel's system access">De-active
								Channel</a></td>
						</tr>
					</c:if>
					<c:if test="${! channel.active}">
						<tr>
							<td style="border-right: 1px #9CBEE7 solid;" width=20><img
									src="<c:url value="/images/icons/user1_back.gif"/>" width="16" height="16">
							</td>
							<td>&nbsp;<a href="ActionSetUserState.jsp?id=${param.id}&state=1" title="Allow this channel to access the system">Activate
								Channel</a></td>
						</tr>
					</c:if>
				</table>
			</td>
		</tr>
	</table>
</form>--%>
<%--</div>--%>
</body>
</html>