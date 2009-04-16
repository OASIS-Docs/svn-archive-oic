<?xml version="1.0"?>

<!-- 
   Converts an XML test case scenario to an (X)HTML file

	2009-04-16, Bart Hanssens, Fedict
	For the OASIS OIC TC
	EUPL v1.1
-->

<xsl:stylesheet version="1.0"
		xmlns:xsl="http://www.w3.org/1999/XSL/Transform"
		xmlns="http://www.w3.org/1999/xhtml">
	<xsl:strip-space elements="*"/>
	<xsl:output method="xml" indent="yes" standalone="yes"/>
	

<!-- step-by-step scenario -->
<xsl:template name="scenario">
	<xsl:param name="title"/>
	<xsl:param name="scenario"/>
	
	<h3><xsl:value-of select="$title"/></h3>
	Assertion: 
	<a href="../../assertions/html/{$scenario/@assertion-set}.html#{$scenario/@assertion}">
		<xsl:value-of select="$scenario/@assertion"/>
	</a>
	
	<ol>
	<xsl:for-each select="$scenario/step">
		<li><xsl:value-of select="."/></li>
	</xsl:for-each>
	</ol>	
</xsl:template>


<!-- "main" -->
<xsl:template match="doctest">
	<html>
		<head>
			<title>OASIS OIC TC Test Case</title>
			<link rel="stylesheet" type="text/css" href="layout.css"/>
		</head>
		<body>
			<h1><xsl:value-of select="@name"/></h1>
			
			<h2>Contact</h2>
			<p>
			<xsl:value-of select="author"/> (<xsl:value-of select="author/@email"/>)
			</p>
			
			<h2>Description</h2>
			<p>
			<xsl:value-of select="description"/>
			</p>
			
			<h2>Files</h2>
			<ul>
			<xsl:for-each select="input/file">
				<li><a href="../../documents/{@location}">
					<xsl:value-of select="@location"/></a></li>
			</xsl:for-each>
			</ul>
			
			<h2>Scenarios</h2>
			<xsl:call-template name="scenario">
				<xsl:with-param name="title">Reading</xsl:with-param>
				<xsl:with-param name="scenario" select="scenario[@type='read']"/>
			</xsl:call-template>
			
			<xsl:call-template name="scenario">
				<xsl:with-param name="title">Writing</xsl:with-param>
				<xsl:with-param name="scenario" select="scenario[@type='write']"/>
			</xsl:call-template>
			
			<xsl:call-template name="scenario">
				<xsl:with-param name="title">Updating</xsl:with-param>
				<xsl:with-param name="scenario" select="scenario[@type='update']"/>
			</xsl:call-template>

			<!-- copyright and subversion id tag -->
			<hr/>
			<hr/>
			<xsl:text>2009 Copyright OASIS OIC TC</xsl:text>
			<br/>
			<xsl:text>SVN $Id$</xsl:text>
		</body>
	</html>
</xsl:template>

</xsl:stylesheet>
