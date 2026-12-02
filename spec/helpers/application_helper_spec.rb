# frozen_string_literal: true

require "rails_helper"

RSpec.describe ApplicationHelper, type: :helper do
  describe "#nav_link_to" do
    it "marks the current page as active" do
      allow(helper).to receive(:current_page?).with(teams_path).and_return(true)
      allow(helper).to receive(:request).and_return(
        instance_double(ActionDispatch::Request, path: "/teams")
      )

      html = helper.nav_link_to("Teams", teams_path)

      expect(html).to include("bg-slate-900")
      expect(html).to include("Teams")
      expect(html).to include(teams_path)
    end

    it "marks nested paths as active except the root" do
      allow(helper).to receive(:current_page?).with(teams_path).and_return(false)
      allow(helper).to receive(:request).and_return(
        instance_double(ActionDispatch::Request, path: "/teams/1")
      )

      html = helper.nav_link_to("Teams", teams_path)

      expect(html).to include("bg-slate-900")
    end

    it "does not treat nested paths as active for the root" do
      allow(helper).to receive(:current_page?).with(root_path).and_return(false)
      allow(helper).to receive(:request).and_return(
        instance_double(ActionDispatch::Request, path: "/teams")
      )

      html = helper.nav_link_to("Home", root_path)

      expect(html).to include("text-slate-600")
      expect(html).not_to include("bg-slate-900")
    end
  end

  describe "#flash_class" do
    it "styles notices" do
      expect(helper.flash_class(:notice)).to include("emerald")
    end

    it "styles alerts" do
      expect(helper.flash_class("alert")).to include("rose")
    end

    it "falls back for unknown types" do
      expect(helper.flash_class(:info)).to include("slate")
    end
  end

  describe "#metric_cell" do
    it "renders an em dash for nil" do
      expect(helper.metric_cell(nil)).to eq("—")
    end

    it "returns the value otherwise" do
      expect(helper.metric_cell(12)).to eq(12)
    end
  end

  describe "#button_classes" do
    it "defaults to primary" do
      expect(helper.button_classes).to eq("btn btn-primary")
    end

    it "supports secondary and danger variants" do
      expect(helper.button_classes(:secondary)).to eq("btn btn-secondary")
      expect(helper.button_classes("danger")).to eq("btn btn-danger")
    end
  end
end
