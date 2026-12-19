<%@ page import="com.ads.agropay.console.services.ConsoleApplicationCore" %>
<%@ page import="com.ads.agropay.persistence.views.Contract" %>
<%@ page import="org.joda.time.DateTime" %>
<%
	String compoundValue = request.getParameter("contractId");
	String[] values = compoundValue.split("@");
	long contractId = -1L;
	if(values.length>1){
		contractId = Long.parseLong(values[1]);
	}
	Contract contract =	ConsoleApplicationCore.getInstance().getContractResource().getById(contractId).getPayload();

	// set content type and xml tag
	response.addHeader("Expires","-1");
	response.addHeader("Pragma","no-cache");
	response.setContentType("text/xml");
	long contractVolume, deliveredVolume, volumeSold,soldQty = 0;
	DateTime snapshotTime = new DateTime();
	try{
		snapshotTime = new DateTime(System.currentTimeMillis());
		// output data in XML format
		out.println("<data>");
		contractVolume = contract.getContractVolume();
		out.println("<item id='contractVolume'>");
		out.println("<totalVolume>");
		out.println(contractVolume); //show thousands of kwacha
		out.println("</totalVolume>");
		out.println("<stockState>");
		out.println("Contract Volume");
		out.println("</stockState>");
		out.println("</item>");
		deliveredVolume =  contract.getDeliveredVolume();
		out.println("<item id='deliveredVolume'>");
		out.println("<totalVolume>");
		out.println(deliveredVolume); //show thousands of kwacha
		out.println("</totalVolume>");
		out.println("<stockState>");
		out.println("Delivered");
		out.println("</stockState>");
		out.println("</item>");
		volumeSold = contract.getSoldVolume();
		out.println("<item id='volumeSold'>");
		out.println("<totalVolume>");
		out.println(volumeSold/100); //show thousands of kwacha
		out.println("</totalVolume>");
		out.println("<stockState>");
		out.println("Sold");
		out.println("</stockState>");
		out.println("</item>");

		out.write("</data>");


	}catch(Exception ex){
		ex.printStackTrace();
	}
%>