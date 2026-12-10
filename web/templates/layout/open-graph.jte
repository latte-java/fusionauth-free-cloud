@import org.lattejava.fafc.model.Instance
@param String title
@param String description
@param String path
@param String image

<%-- The tags a chat app or a social site reads to show a link to a public page as a card: the Open Graph tags, and
     the one Twitter tag that asks for the large picture. Such a site needs whole addresses, so the page and the
     picture are always at the production domain. `image` is the name of a file in /static/images/og, without .png.
     `latte og-images` makes those files, each 1200 by 630. --%>
!{String site = "https://" + Instance.DOMAIN;}
<meta property="og:type" content="website">
<meta property="og:site_name" content="FusionAuth Free Cloud">
<meta property="og:title" content="${title}">
<meta property="og:description" content="${description}">
<meta property="og:url" content="${site}${path}">
<meta property="og:image" content="${site}/static/images/og/${image}.png">
<meta property="og:image:type" content="image/png">
<meta property="og:image:width" content="1200">
<meta property="og:image:height" content="630">
<meta property="og:image:alt" content="${title}">
<meta name="twitter:card" content="summary_large_image">
