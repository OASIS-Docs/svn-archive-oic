<?xml version="1.0"?>

<!-- 
 doctest to HTML XSLT 2 stylesheet, it converts a doctest xml file to a nicer looking XHTML page 
 $Id$
 2009 Bart Hanssens
-->

<xsl:stylesheet xmlns:xsl="http://www.w3.org/1999/XSL/Transform" 
	xmlns:doctest="http://docs.oasis-open.org/ns/doctest/wd-20090205"
	version="2.0">
<xsl:output method="xhtml" indent="yes"/>

<xsl:template match="doctest:test-group">
	<h1>ODF Test Group</h1>
	<h2>ID: <xsl:value-of select="@xml:id"/></h2>
	<h3>Tests: <xsl:value-of select="count(//doctest:test)"/></h3>
	<table>
		<xsl:apply-templates/>
	</table>
</xsl:template>

<xsl:template match="doctest:author">
	<tr>
	<th>Author</th>
	<td>
	<xsl:choose>
		<xsl:when test="exists(@website)">
			<a href="{@website}"><xsl:value-of select="."/></a>
		</xsl:when>
		<xsl:otherwise>
			<xsl:value-of select="."/>
		</xsl:otherwise>
	</xsl:choose>
	<xsl:if test="exists(@email)">
		<xsl:text> (</xsl:text>
			<a href="mailto:{@email}"><xsl:value-of select="@email"/></a>
		<xsl:text>)</xsl:text>
	</xsl:if>
	</td>
	</tr>
</xsl:template>

<xsl:template match="doctest:scenario">
	<tr>
	<th>Scenario</th>
	<td>
	<p>
	<xsl:value-of select="doctest:description"/>
	</p>
	<ol>
	<xsl:for-each select="doctest:step">
		<li><xsl:value-of select="."/></li>
	</xsl:for-each>
	</ol>
	</td>
	</tr>
</xsl:template>

<xsl:template match="doctest:test">
	<tr>
	<th>Test</th>
	<td>
		<table>
		<tr>
			<th>ID</th>
			<td><xsl:value-of select="@xml:id"/></td>
		</tr>
		<tr>
			<th>Application</th>
			<td><xsl:value-of select="@application"/></td>
		</tr>
		<tr>
			<th>Description</th>
			<td><xsl:value-of select="doctest:description"/></td>
		</tr>
		<xsl:for-each select="doctest:doc-spec">
			<tr>
				<th>Doc spec</th>
				<td>
				<xsl:call-template name="spec-writer">
					<xsl:with-param name="node" select="."/>
				</xsl:call-template>
				</td>
			</tr>
		</xsl:for-each>
		<xsl:for-each select="doctest:other-spec">
			<tr>
				<th>Other spec</th>
				<td>
				<xsl:call-template name="spec-writer">
					<xsl:with-param name="node" select="."/>
				</xsl:call-template>
				</td>
			</tr>
		</xsl:for-each>
		</table>
	</td>
	</tr>
</xsl:template>

<xsl:template name="spec-writer">
	<xsl:param name="node"/>
	<xsl:value-of select="$node"/>
	<xsl:if test="exists($node/@*)">
		<br />
		<xsl:if test="exists($node/@use)">
			<xsl:text>Usage </xsl:text><xsl:value-of select="$node/@use"/>
		</xsl:if>
		<xsl:text> (</xsl:text>
		<xsl:if test="exists($node/@version)">
			<xsl:text>version </xsl:text><xsl:value-of select="$node/@version"/>
		</xsl:if>
		<xsl:if test="exists($node/@section)">
			<xsl:text>, section </xsl:text><xsl:value-of select="$node/@section"/>
		</xsl:if>
		<xsl:text>)</xsl:text>
	</xsl:if>
</xsl:template>

<xsl:template match="/">
	<html>
		<head>
		<style>
		h1 { border-bottom: solid black };
		table { border: solid black 1px; 
				border-collapse: collapse; 
				width: 90%; };
		th { background-color: gray;
				border: solid black 1px; 
				padding: 3px; 
				width: 10% };
		td { border: solid black 1px; 
			padding: 3px; };
		</style>
		</head>
	<body>
	<xsl:apply-templates/>
	</body>
	</html>
</xsl:template>

</xsl:stylesheet>