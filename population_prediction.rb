#!/usr/bin/env ruby
# 中国人口预测模型 (2025-2100)
# 基于population.json数据，男女比例各50%，按年龄数据平均计算出生人口

require 'json'
require 'pp'

class PopulationPredictor

  attr_accessor :year_population, :start_year, :end_year

  def initialize(fertility_rate, end_year)
    @fertility_rate = fertility_rate
    @base_data = JSON.parse(File.read('population.json'))
    @results = []
    @end_year = end_year
    @max_life = 80
    @baby_years = (18 .. 35).to_a

    initialize_population
  end

  def initialize_population
    @start_year = @base_data["reference_year"].to_i
    # 从population.json初始化人口数据
    @year_population = {}
    @base_data['age_groups'].each do |group_key, group_data|
      age_range = group_key
      next unless age_range

      count = group_data['count']
      s = age_range.split("_")
      years = (s[0].to_i .. (s[1] == "plus" ? @max_life : s[1].to_i))
      years.each do |age|
        @year_population[@start_year - age] = count / years.count
      end
    end
  end

  def total
    @year_population.map do |k, v|
      (k <= @end_year - @max_life) ? 0 : v
    end.sum
  end

  def predict
    (@start_year+1..@end_year).each do |year|

      # 计算新生儿
      new_borns = @baby_years.sum do |age|
        women = @year_population[year - age] / 2.0
        every_year_rate = @fertility_rate / @baby_years.count.to_f
        women * every_year_rate
      end
      @year_population[year] = new_borns

      # kill old
      # @year_population.delete(year - @max_life)
    end
  end

end


def run
  # 运行三种生育率情景的预测
  scenarios = {
    "fertility_1.0" => 1.0,
    "fertility_1.5" => 1.5,
    "fertility_2.0" => 2.0
  }

  results = {}
  end_year = 2100

  scenarios.each do |name, fertility_rate|
    puts "正在计算 #{name} 情景..."
    predictor = PopulationPredictor.new(fertility_rate, end_year)
    predictor.predict
    results[name] = {
      name: name,
      end_year: end_year,
      total: predictor.total,
      # {"2025" => 9683200, "2026" => 9683200, ...}
      year_population: predictor.year_population,
    }
  end

  # 保存结果到JSON文件
  File.write("results.json", JSON.pretty_generate(results))

  puts "预测完成！结果已保存到 source.json"
  results.each do |name, result|
    total = result[:total]
    puts "#{name}, #{(total / 10000_0000.0).round(2) }亿"
  end
end

run
