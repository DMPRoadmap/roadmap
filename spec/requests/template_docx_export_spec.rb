# frozen_string_literal: true

require 'rails_helper'
require 'zip'

RSpec.describe 'Template DOCX export', type: :request do
  let(:template) { create(:template, :published, title: 'Exportable template', phases: 1) }
  let!(:section) { create(:section, phase: template.phases.first, title: 'Export section') }
  let!(:question) { create(:question, :textarea, section: section, text: 'Export question') }

  it 'returns a readable Word document for the public template' do
    get template_export_path(template.family_id, format: :docx)

    expect_template_docx
  end

  it 'returns a readable Word document for the organization admin' do
    sign_in create(:user, :org_admin, org: template.org)
    get template_export_org_admin_template_path(template, format: :docx)

    expect_template_docx
  end

  # rubocop:disable Metrics/AbcSize
  def expect_template_docx
    expect(response).to have_http_status(:ok)
    expect(response.media_type).to eq('application/vnd.openxmlformats-officedocument.wordprocessingml.document')
    expect(response.headers['Content-Disposition']).to include("Exportable_template_v#{template.version}.docx")
    Zip::File.open_buffer(response.body) do |archive|
      document = Nokogiri::XML(archive.read('word/document.xml'))
      expect(document.text).to include(template.title, section.title, question.text)
    end
    # rubocop:enable Metrics/AbcSize
  end
end
