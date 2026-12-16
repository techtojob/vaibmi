module EmailHelpers
  def emails = ActionMailer::Base.deliveries

  def emailed_link
    URI(Nokogiri::HTML(emails.last.html_part&.decoded || emails.last.body.decoded).at_css("a")[:href]).request_uri
  end
end

RSpec.configure do |config|
  config.include ActiveJob::TestHelper
  config.include EmailHelpers
  config.before { ActionMailer::Base.deliveries.clear }
end
