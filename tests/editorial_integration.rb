# Read built pages as UTF-8 regardless of the machine locale.
Encoding.default_external = Encoding::UTF_8

require 'nokogiri'
require 'uri'
require 'time'
require 'jekyll'

root = File.expand_path(ARGV[0] || ENV['SITE_DIR'] || '../_site', __dir__)
def page(root, path)
  file = File.join(root, path.sub(%r{^/}, ''))
  raise "Missing #{path}" unless File.file?(file)
  Nokogiri::HTML(File.read(file))
end
def check(condition, message)
  raise message unless condition
end

# Editorial edits may add, remove, hold or reschedule content. Compare output
# with the current published source, not a fixed count from the redesign date.
source = File.expand_path('..', __dir__)
source_site = Jekyll::Site.new(Jekyll.configuration(
  'source' => source,
  'destination' => root,
  'config' => File.join(source, '_config.yml'),
  'future' => false,
  'quiet' => true
))
source_site.read
published = %w[posts press_releases case_studies].to_h do |name|
  docs = source_site.collections.fetch(name).docs.select do |doc|
    doc.data['published'] != false && doc.date <= source_site.time
  end.sort_by(&:date).reverse
  [name, docs]
end

home = page(root, '/index.html')
lead = home.at_css('.lead h2 a')
newest_story = published['posts'].first
newest_release = published['press_releases'].first
# An announcement leads when it carries the same date as the newest story.
expected_lead = newest_release && newest_release.date >= newest_story.date ? newest_release : newest_story
normalize_title = ->(text) { text.to_s.gsub(/\s+/, ' ').gsub(/,\s*/, ', ').strip }
check(lead && normalize_title.call(lead.text) == normalize_title.call(expected_lead.data['title']), 'Newest story or announcement is not the lead')
cards = home.css('.latest .story-grid .story-tile')
check(cards.length == 5, "Expected five latest cards, got #{cards.length}")
check(cards.map { |card| card['data-category'] }.tally == { 'Stories' => 3, 'Announcements' => 1, 'Case studies' => 1 }, 'Latest category mix changed')
check(home.at_css('.podcast-embed iframe[src^="https://embed.podcasts.apple.com/"][src*="id1850064796"]'), 'Apple Podcasts player missing')
hold_is_future = Time.now.utc < Time.parse('2026-10-02T14:00:00Z')
check(!home.text.include?('Hospitality Was in the Brief'), 'Future story on homepage') if hold_is_future

archives = {
  '/blog.html' => ['Stories', 'posts'],
  '/press.html' => ['Announcements', 'press_releases'],
  '/case-studies.html' => ['Case studies', 'case_studies']
}
archives.each do |path, (category, collection)|
  doc = page(root, path)
  slash_path = path.sub(/\.html$/, '/index.html')
  slash_doc = page(root, slash_path)
  cards = doc.css('.story-tile')
  slash_cards = slash_doc.css('.story-tile')
  check(cards.all? { |card| card['data-category'] == category }, "#{path}: wrong card category")
  links = ->(nodes) { nodes.map { |card| card.at_css('h3 a')&.[]('href') } }
  expected_links = published.fetch(collection).map(&:url)
  check(links.call(cards) == expected_links, "#{path}: archive differs from published source (expected #{expected_links.length} cards, got #{cards.length})")
  check(links.call(cards) == links.call(slash_cards), "#{path}: slash archive card links differ")
  check(!links.call(cards).include?(nil), "#{path}: card link missing")
  check(!doc.text.include?('Hospitality Was in the Brief'), "#{path}: future story leaked") if hold_is_future
end

{ '/media-kit/index.html' => '/media-kit.html', '/archive/index.html' => '/' }.each do |path, target|
  doc = page(root, path)
  check(doc.at_css('meta[http-equiv="refresh"]')&.[]('content') == "0; url=#{target}", "#{path}: redirect missing")
  check(URI(doc.at_css('link[rel="canonical"]')&.[]('href')).path == target, "#{path}: canonical target changed")
  check(doc.at_css('main a')&.[]('href') == target, "#{path}: visible fallback missing")
  check(doc.at_css('link[rel="stylesheet"]')&.[]('href')&.include?('/assets/css/editorial.css'), "#{path}: stylesheet missing")
  check(!doc.at_css('.hero, .hero-modern'), "#{path}: old template remained")
end

copy_script = File.read(File.join(root, 'assets/js/editorial.js'))
media_kit = page(root, '/media-kit.html')
check(media_kit.css('[data-copy-target]').length == 1, 'Media kit copy action missing')
check(media_kit.css('script:not([src])').none? { |script| script.text.include?('data-copy-target') }, 'Duplicate media kit copy handler')
check(copy_script.include?("button.innerHTML = original") && copy_script.include?("button.textContent = 'Copy failed'"), 'Copy feedback restoration missing')

articles = Dir.glob(File.join(root, '{blog,press,case-studies}', '**', '*.html')).select do |file|
  Nokogiri::HTML(File.read(file)).at_css('.article__body')
end
expected_routes = published.values.flatten.map(&:url).sort
actual_routes = articles.map { |file| file.delete_prefix(root).sub(%r{index\.html$}, '') }.sort
check(actual_routes == expected_routes, "Article routes differ from published source: missing #{(expected_routes - actual_routes).inspect}; unexpected #{(actual_routes - expected_routes).inspect}")
articles.each do |file|
  doc = Nokogiri::HTML(File.read(file))
  route = file.delete_prefix(root)
  body = doc.at_css('.article__body')
  check(body && !body.text.strip.empty?, "#{route}: article body missing")
  check(doc.at_css('h1') && doc.at_css('h1').text.strip.length > 2, "#{route}: title missing")
  canonical = doc.at_css('link[rel="canonical"]')&.[]('href')
  expected_path = route.sub(%r{index\.html$}, '')
  check(canonical && URI(canonical).path == expected_path, "#{route}: canonical path changed")
  check(doc.at_css('meta[property="og:image"]'), "#{route}: social image missing")
end
check(Dir.glob(File.join(root, 'blog/2026/10/02/*')).empty?, 'Future story output exists') if hold_is_future
%w[feed.xml feed-blog.xml feed-press.xml feed-case-studies.xml].each do |name|
  xml = Nokogiri::XML(File.read(File.join(root, name)))
  check(xml.errors.empty? && !xml.css('item').empty?, "#{name}: invalid or empty feed")
end
%w[docs tests scripts ops .superpowers CLAUDE.md CONTENT-GUIDE.md].each do |name|
  check(!File.exist?(File.join(root, name)), "Internal material published: #{name}")
end
%w[assets/css/editorial.css assets/js/editorial.js assets/downloads/nevada-electric-highway.pdf].each do |name|
  check(File.file?(File.join(root, name)), "Asset missing: #{name}")
end
if (baseline = ENV['BASELINE_DIR'])
  old_articles = Dir.glob(File.join(baseline, '{blog,press,case-studies}', '**', '*.html')).select do |file|
    Nokogiri::HTML(File.read(file)).at_css('.article__body')
  end
  check(articles.length >= old_articles.length, 'Published article count decreased from baseline')
  normalize = ->(node) { node.inner_html.gsub(/>\s+</, '><').strip }
  old_articles.each do |old_file|
    route = old_file.delete_prefix(baseline)
    new_file = File.join(root, route)
    check(File.file?(new_file), "Existing route missing: #{route}")
    old_doc = Nokogiri::HTML(File.read(old_file))
    new_doc = Nokogiri::HTML(File.read(new_file))
    check(normalize.call(old_doc.at_css('.article__body')) == normalize.call(new_doc.at_css('.article__body')), "Article body changed: #{route}")
    check(old_doc.at_css('h1').text.strip == new_doc.at_css('h1').text.strip, "Article title changed: #{route}")
    old_downloads = old_doc.css('a[download]').map { |a| a['href'] }
    new_downloads = new_doc.css('a[download]').map { |a| a['href'] }
    check((old_downloads - new_downloads).empty?, "Article download changed: #{route}")
  end
  %w[feed.xml feed-blog.xml feed-press.xml feed-case-studies.xml].each do |name|
    old_items = Nokogiri::XML(File.read(File.join(baseline, name))).css('item')
    new_items = Nokogiri::XML(File.read(File.join(root, name))).css('item')
    check(new_items.length >= old_items.length, "Feed item count decreased: #{name}")
    old_titles = old_items.map { |item| item.at_css('title')&.text }
    new_titles = new_items.map { |item| item.at_css('title')&.text }
    check((old_titles - new_titles).empty?, "Feed items changed: #{name}")
  end
  puts "PASS: all #{old_articles.length} baseline article bodies, routes, titles, downloads, and feed item titles preserved"
end
puts "PASS: dynamic lead and five cards, complete archives, #{articles.length} article routes, feeds, assets, scheduled hold, and internal exclusions"
