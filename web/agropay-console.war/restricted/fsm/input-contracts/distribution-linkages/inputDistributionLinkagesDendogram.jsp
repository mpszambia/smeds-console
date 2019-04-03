<%--
  Created by IntelliJ IDEA.
  User: marcus
  Date: 07/06/2016
  Time: 8:06 PM
  To change this template use File | Settings | File Templates.
--%>
<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<!DOCTYPE html>
<meta charset="utf-8">
<style>

    .node circle {
        fill: #fff;
        stroke: #47b429;
        stroke-width: 1.5px;
    }

    .node {
        font: 10px sans-serif;
    }

    .link {
        fill: none;
        stroke: #ccc;
        stroke-width: 1.5px;
    }

</style>
<body>
<script src="<c:url value="/javascript/d3js/d3.v3.min.js"/>"></script>
<script>

    var width = 900,
        height = 400;

    var cluster = d3.layout.cluster().size([height, width - 500]);

    var svg = d3.select("body").append("svg")
        .attr("width", width)
        .attr("height", height)
        .append("g")
        .attr("transform", "translate(250,0)");

    d3.json("generateDistributionDendogramFlareData.jsp?productId=${param.productId}", function (error, root) {
        if (error) throw error;

        var nodes = cluster.nodes(root), links = cluster.links(nodes);

        var link = svg.selectAll(".link")
            .data(links)
            .enter().append("path")
            .attr("class", "link")
            .attr("d", function (d) {
                return "M" + d.source.y + "," + d.source.x
                    + "C" + d.source.y + "," + d.source.x
                    + " " + d.source.y + "," + d.target.x
                    + " " + d.target.y + "," + d.target.x;
            });

        var node = svg.selectAll(".node")
            .data(nodes)
            .enter().append("g")
            .attr("class", "node")
            .attr("transform", function (d) {
                return "translate(" + d.y + "," + d.x + ")";
            });

        node.append("circle")
            .attr("r", 4.5);

        node.append("text")
            .attr("dx", function (d) {
                return d.children ? -8 : 8;
            })
            .attr("dy", -6)
            .style("text-anchor", function (d) {
                return d.children ? "end" : "start";
            })
            .text(function (d) {
                return d.name;
            });
    });

    d3.select(self.frameElement).style("height", height + "px");

</script>
</body>


