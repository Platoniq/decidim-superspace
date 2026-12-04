# frozen_string_literal: true

require "spec_helper"

module Decidim
  module Superspaces
    describe Superspace do
      subject { build(:superspace) }

      it { is_expected.to be_valid }

      describe "#assemblies" do
        let(:superspace) { create(:superspace) }
        let(:first) { create(:assembly, organization: superspace.organization) }
        let(:second) { create(:assembly, organization: superspace.organization) }
        let(:third) { create(:assembly, organization: superspace.organization) }

        before do
          [first, second, third].each { |space| create(:superspaces_participatory_space, superspace:, participatory_space: space) }
        end

        it "keeps the order the spaces were added in when nothing is ordered" do
          expect(superspace.assemblies).to eq([first, second, third])
        end

        it "follows the positions set by the admins, unordered spaces last" do
          superspace.space_links("Decidim::Assembly").find_by(participatory_space: third).update!(position: 1)
          superspace.space_links("Decidim::Assembly").find_by(participatory_space: first).update!(position: 2)
          expect(superspace.assemblies).to eq([third, first, second])
        end
      end
    end
  end
end
