require "rails_helper"

describe SecretService do

  let(:to_email) { "to@example.com" }
  let(:from_email) { "from@example.com" }
  let(:secret_info) { "My Secret Info" }

  before do
    allow(Rails.configuration).to receive(:topsekrit_authorisation_setting) { :open }
  end

  describe "#encrypt_new_secret" do

    let(:secret) {
      SecretService.encrypt_new_secret( { secret: secret_info,
                                          to_email: to_email,
                                          from_email: from_email }) }
    let(:invalid_secret) {
      SecretService.encrypt_new_secret( { to_email: to_email,
                                          from_email: from_email }) }

    it "does not save the record if no secret is provided" do
      expect(invalid_secret.persisted?).to eq(false)
    end

    it "saves an encrypted secret, salt, and iv" do
      expect(secret.encrypted_secret).to_not be_nil
      expect(secret.encrypted_secret_salt).to_not be_nil
      expect(secret.encrypted_secret_iv).to_not be_nil
    end

  end

  describe "#decrypt_secret!" do

    let!(:secret) {
      SecretService.encrypt_new_secret( { secret: secret_info,
                                          to_email: to_email,
                                          from_email: from_email,
                                          expire_at: Time.now + 7.days})
    }
    let!(:retrieved_secret) { Secret.find(secret.id) }
    let(:secret_key) { ActionMailer::Base.deliveries.last.to_s.match(/\?key=(\w+)/)[1] }

    it "raises an error if no key is provided" do
      expect{
        SecretService.decrypt_secret!(retrieved_secret,nil)
      }.to raise_error(ArgumentError)
    end

    it "raises an error if the incorrect key is provided, and does not delete the encrypted secret" do
      expect{
        key = "needs-to-be-at-least-32-bytes-long"
        SecretService.decrypt_secret!(retrieved_secret, key)
      }.to raise_error(OpenSSL::Cipher::CipherError)
      expect(retrieved_secret.encrypted_secret).to_not be_nil
    end

    it "returns the secret if the correct key is provided" do
      expect(SecretService.decrypt_secret!(retrieved_secret, secret_key)).to eq(secret_info)
    end

    it "deletes the encrypted secret when is has been accessed" do
      SecretService.decrypt_secret!(retrieved_secret, secret_key)
      retrieved_secret.reload
      expect(retrieved_secret.encrypted_secret).to be_nil
    end

    it "marks the secret as consumed when it is accessed" do
      SecretService.decrypt_secret!(retrieved_secret, secret_key)
      retrieved_secret.reload
      expect(retrieved_secret.consumed_at).to_not be_nil
    end

    it "only returns the secret once when two requests have already loaded it" do
      requests = Array.new(2) { Secret.find(secret.id) }
      expect(requests.map { |s| SecretService.correct_key?(s, secret_key) }).to eq([true, true])
      ActionMailer::Base.deliveries.clear

      results = requests.map { |s| SecretService.decrypt_secret!(s, secret_key) }

      expect(results).to eq([secret_info, nil])
      expect(ActionMailer::Base.deliveries.count).to eq(1)
    end

    context "when two requests arrive at the same moment" do
      # Each thread needs its own database connection to compete for the row.
      self.use_transactional_tests = false

      it "only returns the secret to one of them" do
        key = secret_key
        ready = Queue.new
        start = Queue.new
        threads = Array.new(2) do
          Thread.new do
            ActiveRecord::Base.connection_pool.with_connection do
              request = Secret.find(secret.id)
              SecretService.correct_key?(request, key)
              ready << true
              start.pop
              SecretService.decrypt_secret!(request, key)
            end
          end
        end
        2.times { ready.pop }
        2.times { start << true }

        expect(threads.map(&:value)).to contain_exactly(secret_info, nil)
      end
    end

  end

  describe '.correct_key?' do
    let!(:secret) {
      SecretService.encrypt_new_secret( { secret: secret_info,
                                          to_email: to_email,
                                          from_email: from_email,
                                          expire_at: Time.now + 7.days})
    }
    let(:password) { secret.secret_key }

    context 'when the password is correct' do
      it 'returns true' do
        expect(SecretService.correct_key?(secret, password)).to be true
      end
    end

    context 'when decryption raises OpenSSL::Cipher::CipherError' do
      before do
        allow(secret).to receive(:secret).and_raise(OpenSSL::Cipher::CipherError)
      end

      it 'returns false' do
        expect(SecretService.correct_key?(secret, 'any_password')).to be false
      end
    end

    context 'when decryption raises ArgumentError' do
      before do
        allow(secret).to receive(:secret).and_raise(ArgumentError)
      end

      it 'returns false' do
        expect(SecretService.correct_key?(secret, 'any_password')).to be false
      end
    end
  end
end
