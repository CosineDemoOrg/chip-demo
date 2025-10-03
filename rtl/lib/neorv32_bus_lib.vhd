-- ================================================================================ --
-- NEORV32 SoC - Bus Utilities Library                                              --
-- -------------------------------------------------------------------------------- --
-- Shared helpers for bus handshakes, byte-enable generation and data alignment.    --
-- Intended for reuse by DMA and XBUS bridges.                                      --
-- -------------------------------------------------------------------------------- --
-- The NEORV32 RISC-V Processor - https://github.com/stnolting/neorv32              --
-- Copyright (c) NEORV32 contributors.                                              --
-- Copyright (c) 2020 - 2025 Stephan Nolting. All rights reserved.                  --
-- Licensed under the BSD-3-Clause license, see LICENSE for details.                --
-- SPDX-License-Identifier: BSD-3-Clause                                            --
-- ================================================================================ --

library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

package neorv32_bus_lib is

  -- replicate byte 4 times
  function rep4_f(b : std_ulogic_vector(7 downto 0)) return std_ulogic_vector;

  -- convert 2-bit address offset to one-hot 4-bit byte enable
  function onehot_f(sel : std_ulogic_vector(1 downto 0)) return std_ulogic_vector;

  -- align a selected byte of 32-bit word to all byte lanes
  function align_byte_to_word_f(word : std_ulogic_vector(31 downto 0);
                                addr_lsb : std_ulogic_vector(1 downto 0)) return std_ulogic_vector;

  -- swap endianess of a 32-bit word (byteswap)
  function byteswap32_f(word : std_ulogic_vector(31 downto 0)) return std_ulogic_vector;

end package neorv32_bus_lib;


package body neorv32_bus_lib is

  function rep4_f(b : std_ulogic_vector(7 downto 0)) return std_ulogic_vector is
  begin
    return b & b & b & b;
  end function rep4_f;

  function onehot_f(sel : std_ulogic_vector(1 downto 0)) return std_ulogic_vector is
    variable res_v : std_ulogic_vector(3 downto 0);
  begin
    case sel is
      when "00"    => res_v := "0001";
      when "01"    => res_v := "0010";
      when "10"    => res_v := "0100";
      when others  => res_v := "1000";
    end case;
    return res_v;
  end function onehot_f;

  function align_byte_to_word_f(word : std_ulogic_vector(31 downto 0);
                                addr_lsb : std_ulogic_vector(1 downto 0)) return std_ulogic_vector is
  begin
    case addr_lsb is
      when "00"   => return rep4_f(word( 7 downto  0));
      when "01"   => return rep4_f(word(15 downto  8));
      when "10"   => return rep4_f(word(23 downto 16));
      when others => return rep4_f(word(31 downto 24));
    end case;
  end function align_byte_to_word_f;

  function byteswap32_f(word : std_ulogic_vector(31 downto 0)) return std_ulogic_vector is
    variable res_v : std_ulogic_vector(31 downto 0);
  begin
    res_v( 7 downto  0) := word(31 downto 24);
    res_v(15 downto  8) := word(23 downto 16);
    res_v(23 downto 16) := word(15 downto  8);
    res_v(31 downto 24) := word( 7 downto  0);
    return res_v;
  end function byteswap32_f;

end package body neorv32_bus_lib;