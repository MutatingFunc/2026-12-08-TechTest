import Foundation
@testable import ProductsService
import Testing

struct HTMLRendererTests {
    private func bold(_ text: String) -> AttributedString {
        var string = AttributedString(text)
        string.inlinePresentationIntent = .stronglyEmphasized
        return string
    }
    
    private func link(_ text: String, to url: URL) -> AttributedString {
        var string = AttributedString(text)
        string.link = url
        return string
    }
    
    @Test func rendersPlainText() {
        #expect(HTMLRenderer.render("Run with it") == AttributedString("Run with it"))
    }
    
    @Test func separatesParagraphsWithABlankLine() {
        #expect(HTMLRenderer.render("<p>One</p><p>Two</p>") == AttributedString("One\n\nTwo"))
    }
    
    @Test func breaksLinesAtBR() {
        #expect(HTMLRenderer.render("- One<br>- Two<br/>- Three") == AttributedString("- One\n- Two\n- Three"))
    }
    
    @Test func capsConsecutiveBreaksAtOneBlankLine() {
        let html = "<p><strong>A</strong><br></p>\n<p><br>B<br></p>\n<p> </p>\n<p><br>C</p>"
        #expect(HTMLRenderer.render(html) == bold("A") + AttributedString("\n\nB\n\nC"))
    }
    
    @Test(arguments: ["strong", "b"])
    func emboldensStrongText(tag: String) {
        #expect(HTMLRenderer.render("Go <\(tag)>hard</\(tag)>") == AttributedString("Go ") + bold("hard"))
    }
    
    @Test func linksAnchorText() throws {
        let url = try #require(URL(string: "https://www.gymshark.com"))
        let html = #"See <a href="https://www.gymshark.com" target="_blank">more</a>."#
        
        #expect(HTMLRenderer.render(html) == AttributedString("See ") + link("more", to: url) + AttributedString("."))
    }
    
    @Test func stripsUnsupportedTags() {
        let html = #"<meta charset="utf-8"><div><span data-mce-fragment="1">Soft</span> fabric</div>"#
        #expect(HTMLRenderer.render(html) == AttributedString("Soft fabric"))
    }
    
    @Test func collapsesWhitespace() {
        #expect(HTMLRenderer.render("  Soft \n\t fabric  ") == AttributedString("Soft fabric"))
    }
    
    @Test(arguments: [
        ("Salt &amp; pepper", "Salt & pepper"),
        ("&lt;tag&gt;", "<tag>"),
        ("&quot;quoted&quot;", "\"quoted\""),
        ("It&#39;s &apos;fine&apos;", "It's 'fine'"),
        ("No&nbsp;break", "No break"),
        ("&#8217; &#x2019;", "\u{2019} \u{2019}"),
        ("&unknown; &", "&unknown; &"),
    ])
    func decodesEntities(html: String, expected: String) {
        #expect(HTMLRenderer.render(html) == AttributedString(expected))
    }
    
    @Test func treatsUnterminatedTagAsText() {
        #expect(HTMLRenderer.render("5 < 6") == AttributedString("5 < 6"))
    }
}
