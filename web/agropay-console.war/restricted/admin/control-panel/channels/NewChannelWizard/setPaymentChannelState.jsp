<%@ page import="com.mps.payments.merchants.lwsc.console.services.ConsoleApplicationCore" %>
<%@ page import="com.mps.security.web.User" %>
<%@ page import="com.mps.utilipay.merchants.lwsc.legacy.persistence.LWSCPaymentChannel" %>
<%@ page contentType="text/html" %>

<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="sql" uri="http://java.sun.com/jsp/jstl/sql" %>
<%@ taglib prefix="mail" uri="pammail" %>
<%@ taglib prefix="actions" uri="mps-actions" %>
<%@ taglib prefix="util" uri="mps-util" %>


<%

    User creator = (User) request.getSession().getAttribute(User.SessionAttributeName);

    try {

        String channelName = request.getParameter("channelname");
        String channelCode = request.getParameter("channelcode");
        String description = request.getParameter("description");
        String transactionType = request.getParameter("transactiontype");
        String terminalId = request.getParameter("terminalid");

        LWSCPaymentChannel newPaymentChannel = new LWSCPaymentChannel();
        newPaymentChannel.setChannelName(channelName);
        newPaymentChannel.setChannelDescription(description);
        newPaymentChannel.setChannelShortName(channelCode);
        newPaymentChannel.setEDAMSTransType(Long.valueOf(transactionType));
        newPaymentChannel.setMerchantAccountNumber(terminalId);
        newPaymentChannel.setActive(true);
        newPaymentChannel.setCreatedBy(creator.getUserId());

        LWSCPaymentChannel lwscPaymentChannel = ConsoleApplicationCore.getInstance().getPaymentChannelResource().create(newPaymentChannel);
        System.out.println("New Channel ID: " + lwscPaymentChannel.getChannelId());

    } catch (Exception ex) {
        ex.printStackTrace();
    }
%>

<script language="javascript">
    parent.next();
</script>