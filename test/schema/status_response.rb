require 'sus'
require_relative '../support/validate'

describe 'StatusResponse' do
  let(:message) {{
    "mType" => "rSMsg",
    "mId" => "4173c2c8-a933-43cb-9425-66d4613731ed",
    "type" => "StatusResponse",
    "cId" => "O+14439=481WA001",
    "sTs" => "2015-06-08T09:15:18.266Z",
    "sS" => [
      { "sCI" => "S0003", "n" => "inputstatus", "s" => "100101", "q" => "recent" }
    ]
  }}

  it 'accepts valid message' do
    expect( validate(message) ).to be_nil
  end

  it 'accepts SXL-defined JSON values for recent and old statuses' do
    entry = message['sS'].first
    %w[recent old].each do |quality|
      entry['q'] = quality
      [nil, false, 3, 0.5, 'red', ['red', 'green'], { 'colors' => [] }].each do |value|
        entry['s'] = value
        expect(validate(message)).to be_nil
      end
    end
  end

  it 'requires null for unknown and undefined statuses' do
    entry = message['sS'].first
    %w[unknown undefined].each do |quality|
      entry['q'] = quality
      entry['s'] = nil
      expect(validate(message)).to be_nil

      entry['s'] = 'red'
      expect(validate(message)).to be == [['/sS/0/s', 'null']]
    end
  end

  it 'accepts component, subtree and site selectors' do
    ['north/1', 'north/', '/', nil].each do |selector|
      expect( validate(message.merge('cId' => selector)) ).to be_nil
    end
  end

  it 'rejects invalid selectors' do
    ['', '/north', 'north//', ['north/1']].each do |selector|
      expect( validate(message.merge('cId' => selector)) ).not.to be_nil
    end
  end

  it 'catches a missing target selector' do
    message.delete 'cId'
    expect( validate(message) ).to be == (
      [["", "required", {"missing_keys"=>["cId"]}]]
    )
  end

  it 'catches bad status code' do
    message['sS'].first['sCI'] = '/invalid'
    expect( validate(message) ).to be == (
      [["/sS/0/sCI", "pattern"]]
    )
  end

  it 'catches missing sS' do
    message.delete 'sS'
    expect( validate(message) ).to be == (
      [["", "required", {"missing_keys"=>["sS"]}]]
    )
  end

  it 'catches empty sS array' do
    message['sS'].clear
    expect( validate(message) ).to be == (
      [["/sS", "minItems"]]
    )
  end

  it 'catches bad sS type' do
    message['sS'] = {}
    expect( validate(message) ).to be == (
      [["/sS", "array"]]
    )
  end

  it 'catches missing status code id' do
    message['sS'].first.delete 'sCI'
    expect( validate(message) ).to be == (
      [["/sS/0", "required", {"missing_keys"=>["sCI"]}]]
    )
  end

  it 'catches bad status code id' do
    message['sS'].first['sCI'] = 3
    expect( validate(message) ).to be == (
      [["/sS/0/sCI", "string"]]
    )

    message['sS'].first['sCI'] = '/invalid'
    expect( validate(message) ).to be == (
      [["/sS/0/sCI", "pattern"]]
    )
  end

  it 'catches missing name' do
    message['sS'].first.delete 'n'
    expect( validate(message) ).to be == (
      [["/sS/0", "required", {"missing_keys"=>["n"]}]]
    )
  end

  it 'catches bad name type' do
    message['sS'].first['n'] = 3
    expect( validate(message) ).to be == (
      [["/sS/0/n", "string"]]
    )
  end

  it 'catches n set to null' do
    message['sS'].first['n'] = nil
    expect( validate(message) ).to be == (
      [["/sS/0/n", "string"]]
    )
  end

  it 'catches missing value' do
    message['sS'].first.delete 's'
    expect( validate(message) ).to be == (
      [["/sS/0", "required", {"missing_keys"=>["s"]}]]
    )
  end

  it 'catches missing quality' do
    message['sS'].first.delete 'q'
    expect( validate(message) ).to be == (
      [["/sS/0/s", "null"],
       ["/sS/0", "required", {"missing_keys"=>["q"]}]]
    )
  end

  it 'catches bad quality' do
    message['sS'].first['q'] = 'great'
    expect( validate(message) ).to be == (
      [["/sS/0/q", "enum"]]
    )
  end
end
