<?xml version="1.0"?>

<!-- 
   Converts an Test Assertion XML file to an (X)HTML file

	2009-04-21, Bart Hanssens, Fedict
	For the OASIS OIC TC and OASIS TAG TC
	EUPL v1.1
-->

<xsl:stylesheet version="1.0"
		xmlns:xsl="http://www.w3.org/1999/XSL/Transform"
		xmlns="http://www.w3.org/1999/xhtml">
	<xsl:strip-space elements="*"/>
	<xsl:output method="xml" indent="yes" standalone="yes"/>

<xsl:variable name="odf11">
	<xsl:text>http://docs.oasis-open.org/office/v1.1/OS/OpenDocument-v1.1-html/OpenDocument-v1.1.html</xsl:text>
</xsl:variable>


<!-- Details per spec -->
<!-- NOT USED YET
<xsl:template name="odfspecdetails">
	<xsl:param name="version"/>
	<xsl:param name="sections"/>
	
	<h3>ODF <xsl:value-of select="$version"/></h3>
	<ul>
	<xsl:for-each select="$sections">
		<li>
			<xsl:choose>
				<xsl:when test="$version='1.1'">
					Section
					<a href="{$odf11}#outline:{@section}.{.}">
						<xsl:value-of select="@section"/>
					</a>
					:
				</xsl:when>
				<xsl:otherwise>
					Section <xsl:value-of select="@section"/>:
				</xsl:otherwise>
			</xsl:choose>
			<xsl:value-of select="."/>
		</li>
	</xsl:for-each>
	</ul>
</xsl:template>
-->


<!-- Information on test assertion -->
<xsl:template match="TestAssertionID">
	<tr><th>ID:</th><td><xsl:value-of select="."/></td></tr>
</xsl:template>

<xsl:template match="Target">
	<tr><th>Target:</th><td><xsl:value-of select="."/></td></tr>
</xsl:template>

<xsl:template match="NormativeSourceReference">
	<xsl:text>Reference: </xsl:text><xsl:value-of select="."/>
</xsl:template>

<xsl:template match="NormativeSourceText">
	<xsl:text>Text: </xsl:text><xsl:value-of select="."/>
</xsl:template>

<xsl:template match="NormativeSource">
	<tr><th>Normative:</th>
		<td><xsl:apply-templates/></td></tr>
</xsl:template>

<xsl:template match="Prerequisite">
	<tr><th>Prerequisite:</th>
		<td>
		<xsl:if test="@expressionLanguage">
			<xsl:text>(</xsl:text><xsl:value-of select="@expressionLanguage"/><xsl:text>) </xsl:text>
		</xsl:if>
		<xsl:value-of select="."/>
		</td></tr>
</xsl:template>

<xsl:template match="Predicate">
	<tr><th>Predicate:</th>
		<td>
		<xsl:if test="@expressionLanguage">
			<xsl:text>(</xsl:text><xsl:value-of select="@expressionLanguage"/><xsl:text>) </xsl:text>
		</xsl:if>
		<xsl:value-of select="."/>
		</td></tr>
</xsl:template>	

<xsl:template match="PrescriptionLevel">
	<tr><th>Level:</th><td><xsl:value-of select="."/></td></tr>
</xsl:template>

<xsl:template match="Tags">
	<tr><th>Tags:</th><td><xsl:value-of select="."/></td></tr>
</xsl:template>


<!-- Shared parts within a set -->
<xsl:template match="TestAssertionParts">
	<table>
		<xsl:apply-templates/>
	</table>	
</xsl:template>


<!-- The test assertions -->
<xsl:template match="TestAssertion">
	<div class="assert">
	<a name="#{./TestAssertionID}"/>
	<h2>Test Assertion</h2>
	<table>
		<xsl:apply-templates/>
	</table>
	</div>
</xsl:template>


<!-- -->
<xsl:template match="TestAssertionReference">
	<h2>Assertion Reference</h2>
	
	<table>
	<xsl:for-each select=".">
	<tr><th>Reference:</th>
			<td><xsl:value-of select="."/></td></tr>
	</xsl:for-each>
	</table>
</xsl:template>


<!-- Shared context for all assertions -->
<xsl:template match="Shared">
	<h2>Shared Parts</h2>
	<xsl:apply-templates/>
	
	<xsl:if test="Rules">
		<h2>Rules</h2>
	
		<table>
		<xsl:for-each select="Rules">
		<tr><th>Rule:</th>
			<td><xsl:value-of select="."/></td></tr>
		</xsl:for-each>
		</table>
	</xsl:if>
	
	<xsl:if test="Variables">
		<h2>Variables</h2>
	
		<table>
		<xsl:for-each select="Variables">
		<tr><th>Rule:</th>
			<td><xsl:value-of select="."/></td></tr>
		</xsl:for-each>
		</table>
	</xsl:if>
</xsl:template>


<!-- Test assertion info -->
<xsl:template match="TestAssertionSetHeader/ID">
	<tr><th>ID:</th><td><xsl:value-of select="."/></td></tr>
</xsl:template>

<xsl:template match="TestAssertionSetHeader/Name">
	<tr><th>Name:</th><td><xsl:value-of select="."/></td></tr>
</xsl:template>

<xsl:template match="TestAssertionSetHeader/Description">
	<tr><th>Description:</th><td><xsl:value-of select="."/></td></tr>
</xsl:template>


<!-- Start of a set of test assertions -->
<xsl:template match="TestAssertionSetHeader">
	<h1>Test Assertion - <xsl:value-of select="ID"/></h1>
	<div class="header">
		<h2>General Info</h2>
		<table>
			<xsl:apply-templates select="ID|Name|Description"/>
		</table>
		<xsl:apply-templates select="Shared"/>
	</div>
</xsl:template>


<!-- "main" -->
<xsl:template match="TestAssertionSet">
	<html>
		<head>
			<title>Test Assertion Set - <xsl:value-of select="TestAssertionSetHeader/ID"/></title>
			<link rel="stylesheet" type="text/css" href="layout.css"/>
		</head>
		<body>
			<xsl:apply-templates/>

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