# frozen_string_literal: true

require "spec_helper"

module Decidim
  module Superspaces
    describe Superspace do
      subject { build(:superspace) }

      it { is_expected.to be_valid }

      describe "#section_title" do
        subject { build(:superspace, participatory_processes_title: { "en" => "Learning Spaces" }, assemblies_title: {}) }

        it "returns the custom title of a section" do
          expect(subject.section_title("participatory_processes")).to eq("en" => "Learning Spaces")
        end

        it "returns nil for a section without a custom title" do
          expect(subject.section_title("assemblies")).to be_nil
          expect(subject.section_title(:conferences)).to be_nil
        end

        it "returns nil for an unknown section" do
          expect(subject.section_title("statistics")).to be_nil
        end
      end
    end
  end
end
